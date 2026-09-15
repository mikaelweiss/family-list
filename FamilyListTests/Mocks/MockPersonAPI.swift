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
    private var storedPersonsResult: Result<PersonListResponse, Error> = .failure(AppError.network(statusCode: nil))
    private var storedPortraitResults = [String: Result<Data, Error>]()
    private var storedPortraitResult: Result<Data, Error> = .success(Data())
    private var storedFetchPersonsCallCount = 0
    private var storedFetchedPortraitPaths = [String]()

    var personsResult: Result<PersonListResponse, Error> {
        get { lock.withLock { storedPersonsResult } }
        set { lock.withLock { storedPersonsResult = newValue } }
    }

    var portraitResults: [String: Result<Data, Error>] {
        get { lock.withLock { storedPortraitResults } }
        set { lock.withLock { storedPortraitResults = newValue } }
    }

    var portraitResult: Result<Data, Error> {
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

    func fetchPersons() async throws -> PersonListResponse {
        let result = lock.withLock {
            storedFetchPersonsCallCount += 1
            return storedPersonsResult
        }
        return try result.get()
    }

    func fetchPortrait(path: String) async throws -> Data {
        let result = lock.withLock {
            storedFetchedPortraitPaths.append(path)
            return storedPortraitResults[path] ?? storedPortraitResult
        }
        return try result.get()
    }
}
