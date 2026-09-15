//
//  MockPersonAPI.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation

final class MockPersonAPI: PersonAPI, @unchecked Sendable {
    private let lock = NSLock()
    private var storedPersonsResult: Result<PersonListResponse, AppError> = .failure(.network(statusCode: nil))
    private var storedProfileResults = [String: Result<PersonProfileRecord, AppError>]()
    private var storedProfileResult: Result<PersonProfileRecord, AppError> = .failure(.network(statusCode: 404))
    private var storedFetchedProfileIDs = [String]()
    private var storedPortraitResults = [String: Result<Data, AppError>]()
    private var storedPortraitResult: Result<Data, AppError> = .success(Data())
    private var storedFetchPersonsCallCount = 0
    private var storedFetchedPortraitPaths = [String]()

    var personsResult: Result<PersonListResponse, AppError> {
        get { lock.withLock { storedPersonsResult } }
        set { lock.withLock { storedPersonsResult = newValue } }
    }

    var profileResults: [String: Result<PersonProfileRecord, AppError>] {
        get { lock.withLock { storedProfileResults } }
        set { lock.withLock { storedProfileResults = newValue } }
    }

    var profileResult: Result<PersonProfileRecord, AppError> {
        get { lock.withLock { storedProfileResult } }
        set { lock.withLock { storedProfileResult = newValue } }
    }

    var fetchedProfileIDs: [String] {
        lock.withLock { storedFetchedProfileIDs }
    }

    var portraitResults: [String: Result<Data, AppError>] {
        get { lock.withLock { storedPortraitResults } }
        set { lock.withLock { storedPortraitResults = newValue } }
    }

    var portraitResult: Result<Data, AppError> {
        get { lock.withLock { storedPortraitResult } }
        set { lock.withLock { storedPortraitResult = newValue } }
    }

    var fetchPersonsCallCount: Int {
        lock.withLock { storedFetchPersonsCallCount }
    }

    var fetchedPortraitPaths: [String] {
        lock.withLock { storedFetchedPortraitPaths }
    }

    static func returning(_ response: PersonListResponse) -> MockPersonAPI {
        let mock = MockPersonAPI()
        mock.personsResult = .success(response)
        return mock
    }

    func fetchPersons() async throws(AppError) -> PersonListResponse {
        let result = lock.withLock {
            storedFetchPersonsCallCount += 1
            return storedPersonsResult
        }
        return try result.get()
    }

    func fetchProfile(id: String) async throws(AppError) -> PersonProfileRecord {
        let result = lock.withLock {
            storedFetchedProfileIDs.append(id)
            return storedProfileResults[id] ?? storedProfileResult
        }
        return try result.get()
    }

    func fetchPortrait(path: String) async throws(AppError) -> Data {
        let result = lock.withLock {
            storedFetchedPortraitPaths.append(path)
            return storedPortraitResults[path] ?? storedPortraitResult
        }
        return try result.get()
    }
}
