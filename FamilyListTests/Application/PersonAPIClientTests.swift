//
//  PersonAPIClientTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import Testing

private final class RequestRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var requests = [URLRequest]()

    var lastURLString: String? {
        lock.withLock { requests.last?.url?.absoluteString }
    }

    func record(_ request: URLRequest) {
        lock.withLock { requests.append(request) }
    }
}

private enum TransportStubError: Error {
    case couldNotBuildResponse
}

private func httpResponse(for request: URLRequest, status: Int) throws -> HTTPURLResponse {
    guard
        let url = request.url,
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)
    else {
        throw TransportStubError.couldNotBuildResponse
    }
    return response
}

@Suite("PersonAPIClient")
struct PersonAPIClientTests {
    @Test("fetchPersons requests persons.json under the base URL and decodes the fixture")
    func fetchPersonsRequestsPersonsJSONAndDecodesTheFixture() async throws {
        let baseURL = try #require(URL(string: "https://example.test"))
        let recorder = RequestRecorder()
        let fixture = try Fixtures.data(named: "persons")
        let client = PersonAPIClient(baseURL: baseURL) { request in
            recorder.record(request)
            let http = try httpResponse(for: request, status: 200)
            return (fixture, http)
        }

        let response = try await client.fetchPersons()

        #expect(recorder.lastURLString == "https://example.test/persons.json")
        #expect(response.persons.count == 16)
    }

    @Test("fetchProfile requests the person file under the base URL and decodes the fixture")
    func fetchProfileRequestsThePersonFileAndDecodesTheFixture() async throws {
        let baseURL = try #require(URL(string: "https://example.test"))
        let recorder = RequestRecorder()
        let fixture = try Fixtures.data(named: "person")
        let client = PersonAPIClient(baseURL: baseURL) { request in
            recorder.record(request)
            let http = try httpResponse(for: request, status: 200)
            return (fixture, http)
        }

        let profile = try await client.fetchProfile(id: "R9PJ-5MX")

        #expect(recorder.lastURLString == "https://example.test/persons/R9PJ-5MX.json")
        #expect(profile.summary.id == "R9PJ-5MX")
        #expect(profile.relatives.count == 2)
    }

    @Test("fetchPortrait resolves the relative path against the base URL and returns the bytes unchanged")
    func fetchPortraitResolvesTheRelativePathAgainstTheBaseURL() async throws {
        let baseURL = try #require(URL(string: "https://example.test"))
        let recorder = RequestRecorder()
        let portrait = Data([0xFF, 0xD8, 0xFF, 0xE0])
        let client = PersonAPIClient(baseURL: baseURL) { request in
            recorder.record(request)
            let http = try httpResponse(for: request, status: 200)
            return (portrait, http)
        }

        let bytes = try await client.fetchPortrait(path: "portraits/L4RX-9FT.jpg")

        #expect(recorder.lastURLString == "https://example.test/portraits/L4RX-9FT.jpg")
        #expect(bytes == portrait)
    }

    @Test("A status outside the success range becomes a network error carrying that status code")
    func aFailureStatusBecomesANetworkErrorWithThatStatusCode() async throws {
        let baseURL = try #require(URL(string: "https://example.test"))
        let client = PersonAPIClient(baseURL: baseURL) { request in
            let http = try httpResponse(for: request, status: 503)
            return (Data(), http)
        }

        await #expect(throws: AppError.network(statusCode: 503)) {
            try await client.fetchPersons()
        }
    }

    @Test("A transport failure becomes a network error with no status code")
    func aTransportFailureBecomesANetworkErrorWithNoStatusCode() async throws {
        let baseURL = try #require(URL(string: "https://example.test"))
        let client = PersonAPIClient(baseURL: baseURL) { _ in
            throw URLError(.notConnectedToInternet)
        }

        await #expect(throws: AppError.network(statusCode: nil)) {
            try await client.fetchPersons()
        }
    }

    @Test("Malformed JSON behind a success status becomes a decoding error")
    func malformedJSONBecomesADecodingError() async throws {
        let baseURL = try #require(URL(string: "https://example.test"))
        let client = PersonAPIClient(baseURL: baseURL) { request in
            let http = try httpResponse(for: request, status: 200)
            return (Data("{ not json".utf8), http)
        }

        await #expect(throws: AppError.decoding) {
            try await client.fetchPersons()
        }
    }
}
