//
//  PersonAPI.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

protocol PersonAPI: Sendable {
    func fetchPersons() async throws(AppError) -> PersonListResponse
    func fetchProfile(id: String) async throws(AppError) -> PersonProfileRecord
    func fetchPortrait(path: String) async throws(AppError) -> Data
}

struct PersonAPIClient: PersonAPI {
    typealias Transport = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    static let defaultBaseURL: URL = {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "fs-records-sample.vercel.app"
        return components.url ?? URL(filePath: "/")
    }()

    private let baseURL: URL
    /// A closure keeps tests off URLProtocol and the shared session, so they run in parallel.
    private let transport: Transport

    init(
        baseURL: URL = PersonAPIClient.defaultBaseURL,
        transport: @escaping Transport = { try await URLSession.shared.data(for: $0) }
    ) {
        self.baseURL = baseURL
        self.transport = transport
    }

    func fetchPersons() async throws(AppError) -> PersonListResponse {
        try await fetch(PersonListResponse.self, from: baseURL.appending(path: "persons.json"))
    }

    func fetchProfile(id: String) async throws(AppError) -> PersonProfileRecord {
        try await fetch(PersonProfileRecord.self, from: baseURL.appending(path: "persons/\(id).json"))
    }

    func fetchPortrait(path: String) async throws(AppError) -> Data {
        try await load(from: baseURL.appending(path: path))
    }

    private func fetch<Value: Decodable>(_ type: Value.Type, from url: URL) async throws(AppError) -> Value {
        let data = try await load(from: url)
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            Log.network.error("Decoding \(url.absoluteString) failed: \(error.localizedDescription)")
            throw AppError.decoding
        }
    }

    private func load(from url: URL) async throws(AppError) -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport(URLRequest(url: url))
        } catch {
            Log.network.error("Request to \(url.absoluteString) failed: \(error.localizedDescription)")
            throw AppError.network(statusCode: nil)
        }
        guard let http = response as? HTTPURLResponse else {
            Log.network.error("Request to \(url.absoluteString) returned a response that is not HTTP")
            throw AppError.network(statusCode: nil)
        }
        guard (200 ..< 300).contains(http.statusCode) else {
            Log.network.error("Request to \(url.absoluteString) returned status \(http.statusCode)")
            throw AppError.network(statusCode: http.statusCode)
        }
        Log.network.debug("Request to \(url.absoluteString) returned \(data.count) bytes")
        return data
    }
}
