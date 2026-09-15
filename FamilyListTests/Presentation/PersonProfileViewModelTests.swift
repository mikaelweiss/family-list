//
//  PersonProfileViewModelTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import SwiftData
import Testing

@Suite("PersonProfileViewModel")
@MainActor
struct PersonProfileViewModelTests {
    private static let personID = "R9PJ-5MX"

    private struct Harness {
        let directory: URL
        let api: MockPersonAPI
        let viewModel: PersonProfileViewModel
    }

    private func profileRecord() throws -> PersonProfileRecord {
        try JSONDecoder().decode(PersonProfileRecord.self, from: Fixtures.data(named: "person"))
    }

    private func makeHarness() throws -> Harness {
        let container = try ModelContainer(
            for: Person.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let portraits = PortraitStore(directory: directory)
        let record = try profileRecord()
        let api = MockPersonAPI()
        api.profileResults = [Self.personID: .success(record)]
        let store = PersonStore(modelContainer: container, api: api, portraits: portraits)
        return Harness(
            directory: directory,
            api: api,
            viewModel: PersonProfileViewModel(id: Self.personID, store: store)
        )
    }

    private func removeDirectory(_ directory: URL) {
        do {
            try FileManager.default.removeItem(at: directory)
        } catch {
            Issue.record("Cleaning up \(directory.path()) failed: \(error.localizedDescription)")
        }
    }

    @Test("A successful load leaves the error nil and is not loading afterwards")
    func aSuccessfulLoadLeavesTheErrorNil() async throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }

        await harness.viewModel.load()

        #expect(harness.viewModel.error == nil)
        #expect(!harness.viewModel.isLoading)
    }

    @Test("A failing load assigns the thrown error and is not loading afterwards")
    func aFailingLoadAssignsTheThrownError() async throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        harness.api.profileResults = [Self.personID: .failure(.network(statusCode: 503))]

        await harness.viewModel.load()

        #expect(harness.viewModel.error == .network(statusCode: 503))
        #expect(!harness.viewModel.isLoading)
    }

    @Test("A successful load after a failure clears the error")
    func aSuccessfulLoadAfterAFailureClearsTheError() async throws {
        let harness = try makeHarness()
        defer { removeDirectory(harness.directory) }
        let record = try profileRecord()
        harness.api.profileResults = [Self.personID: .failure(.network(statusCode: 503))]

        await harness.viewModel.load()
        harness.api.profileResults = [Self.personID: .success(record)]
        await harness.viewModel.load()

        #expect(harness.viewModel.error == nil)
    }
}
