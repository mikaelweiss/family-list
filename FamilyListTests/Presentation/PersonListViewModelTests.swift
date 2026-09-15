//
//  PersonListViewModelTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import SwiftData
import Testing

@Suite("PersonListViewModel")
@MainActor
struct PersonListViewModelTests {
    private struct Harness {
        let directory: URL
        let api: MockPersonAPI
        let viewModel: PersonListViewModel
    }

    private func emptyResponse() -> PersonListResponse {
        PersonListResponse(updated: "2026-09-14", count: 0, persons: [])
    }

    private func makeHarness() throws -> Harness {
        let container = try ModelContainer(
            for: Person.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let portraits = PortraitStore(directory: directory)
        let api = MockPersonAPI.returning(emptyResponse())
        let store = PersonStore(modelContainer: container, api: api, portraits: portraits)
        return Harness(directory: directory, api: api, viewModel: PersonListViewModel(store: store))
    }

    private func removeDirectory(_ directory: URL) {
        do {
            try FileManager.default.removeItem(at: directory)
        } catch {
            Issue.record("Cleaning up \(directory.path()) failed: \(error.localizedDescription)")
        }
    }

    private func people() -> [Person] {
        [
            PersonFixtures.makePerson(id: "1", givenName: "Ezra", surname: "Whitcomb"),
            PersonFixtures.makePerson(id: "2", givenName: "Whitney", surname: "Thorne"),
            PersonFixtures.makePerson(id: "3", givenName: "Mabel", surname: "Thorne"),
        ]
    }

    @Test("A successful refresh leaves the error nil and is not refreshing afterwards")
    func aSuccessfulRefreshLeavesTheErrorNil() async throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }

        await harness.viewModel.refresh()

        #expect(harness.viewModel.error == nil)
        #expect(!harness.viewModel.isRefreshing)
    }

    @Test("A failing refresh assigns the thrown error and is not refreshing afterwards")
    func aFailingRefreshAssignsTheThrownError() async throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        harness.api.personsResult = .failure(.network(statusCode: 503))

        await harness.viewModel.refresh()

        #expect(harness.viewModel.error == .network(statusCode: 503))
        #expect(!harness.viewModel.isRefreshing)
    }

    @Test("A successful refresh after a failure clears the error")
    func aSuccessfulRefreshAfterAFailureClearsTheError() async throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        harness.api.personsResult = .failure(.network(statusCode: 503))

        await harness.viewModel.refresh()
        harness.api.personsResult = .success(emptyResponse())
        await harness.viewModel.refresh()

        #expect(harness.viewModel.error == nil)
    }

    @Test("An empty search returns every person in the same order")
    func anEmptySearchReturnsEveryPersonInOrder() throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }

        #expect(harness.viewModel.filtered(people()).map(\.id) == ["1", "2", "3"])
    }

    @Test("A search matches a given name or a surname regardless of letter case")
    func aSearchMatchesAGivenNameOrASurnameRegardlessOfCase() throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        harness.viewModel.searchText = "wh"

        #expect(harness.viewModel.filtered(people()).map(\.id) == ["1", "2"])
    }

    @Test("A search of only whitespace returns every person")
    func aSearchOfOnlyWhitespaceReturnsEveryPerson() throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        harness.viewModel.searchText = "   "

        #expect(harness.viewModel.filtered(people()).map(\.id) == ["1", "2", "3"])
    }

    @Test("A search that matches nobody returns an empty list")
    func aSearchThatMatchesNobodyReturnsAnEmptyList() throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        harness.viewModel.searchText = "Zephaniah"

        #expect(harness.viewModel.filtered(people()).isEmpty)
    }
}
