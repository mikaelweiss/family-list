//
//  PersonStoreTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import SwiftData
import Testing

@Suite("PersonStore")
struct PersonStoreTests {
    private struct Harness {
        let container: ModelContainer
        let directory: URL
        let portraits: PortraitStore
        let api: MockPersonAPI
        let store: PersonStore
    }

    private struct StoredProfile {
        let hasProfile: Bool
        let occupation: String?
        let biography: String?
        let relatives: [Relative]
        let sources: [Source]
    }

    private let portrait = Data([0xFF, 0xD8, 0xFF, 0xE0])

    private func fixtureResponse() throws -> PersonListResponse {
        try JSONDecoder().decode(PersonListResponse.self, from: Fixtures.data(named: "persons"))
    }

    private func fixtureProfile() throws -> PersonProfileRecord {
        try JSONDecoder().decode(PersonProfileRecord.self, from: Fixtures.data(named: "person"))
    }

    private func storedProfile(for id: String, in container: ModelContainer) throws -> StoredProfile? {
        let people = try ModelContext(container).fetch(FetchDescriptor<Person>())
        guard let person = people.first(where: { $0.id == id }) else { return nil }
        return StoredProfile(
            hasProfile: person.hasProfile,
            occupation: person.occupation,
            biography: person.biography,
            relatives: person.relatives,
            sources: person.sources
        )
    }

    private func makeHarness(returning response: PersonListResponse) throws -> Harness {
        let container = try ModelContainer(
            for: Person.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let portraits = PortraitStore(directory: directory)
        let api = MockPersonAPI.returning(response)
        api.portraitResult = .success(portrait)
        return Harness(
            container: container,
            directory: directory,
            portraits: portraits,
            api: api,
            store: PersonStore(modelContainer: container, api: api, portraits: portraits)
        )
    }

    private func removeDirectory(_ directory: URL) {
        do {
            try FileManager.default.removeItem(at: directory)
        } catch {
            Issue.record("Cleaning up \(directory.path()) failed: \(error.localizedDescription)")
        }
    }

    private func storedPersons(in container: ModelContainer) throws -> [(id: String, surname: String)] {
        try ModelContext(container).fetch(FetchDescriptor<Person>()).map { ($0.id, $0.surname) }
    }

    private func renamingFirst(in fixture: PersonListResponse, to surname: String) throws -> PersonListResponse {
        let first = try #require(fixture.persons.first)
        let renamed = PersonRecord(
            id: first.id,
            name: PersonRecord.NameRecord(given: first.name.given, surname: surname),
            sex: first.sex,
            living: first.living,
            birth: first.birth,
            death: first.death,
            portraitUrl: first.portraitUrl
        )
        return PersonListResponse(
            updated: fixture.updated,
            count: fixture.count,
            persons: [renamed] + fixture.persons.dropFirst()
        )
    }

    private func droppingFirst(in fixture: PersonListResponse) -> PersonListResponse {
        let remaining = Array(fixture.persons.dropFirst())
        return PersonListResponse(updated: fixture.updated, count: remaining.count, persons: remaining)
    }

    @Test("A first refresh inserts every person in the fixture")
    func firstRefreshInsertsEveryPerson() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }

        try await harness.store.refresh()

        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 16)
        #expect(Set(stored.map(\.id)) == Set(fixture.persons.map(\.id)))
    }

    @Test("A second refresh with a changed surname updates that row and leaves the count alone")
    func secondRefreshUpdatesTheChangedRow() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let changed = try #require(fixture.persons.first)

        try await harness.store.refresh()
        let renamed = try renamingFirst(in: fixture, to: "Ainsworth")
        harness.api.personsResult = .success(renamed)
        try await harness.store.refresh()

        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 16)
        #expect(stored.first { $0.id == changed.id }?.surname == "Ainsworth")
    }

    @Test("A person missing from the second response is deleted along with their portrait")
    func personMissingFromTheSecondResponseIsDeleted() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let removed = try #require(fixture.persons.first)

        try await harness.store.refresh()
        #expect(await harness.portraits.data(for: removed.id) == portrait)
        harness.api.personsResult = .success(droppingFirst(in: fixture))
        try await harness.store.refresh()

        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 15)
        #expect(!stored.contains { $0.id == removed.id })
        #expect(await harness.portraits.data(for: removed.id) == nil)
    }

    @Test("A failing fetch rethrows and leaves the rows from the earlier refresh untouched")
    func aFailingFetchLeavesTheStoredRowsUntouched() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }

        try await harness.store.refresh()
        harness.api.personsResult = .failure(AppError.network(statusCode: 500))

        await #expect(throws: AppError.network(statusCode: 500)) {
            try await harness.store.refresh()
        }
        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 16)
    }

    @Test("Two refreshes started at once leave exactly one row per person")
    func twoConcurrentRefreshesLeaveOneRowPerPerson() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }

        async let first: Void = harness.store.refresh()
        async let second: Void = harness.store.refresh()
        _ = try await (first, second)

        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 16)
    }

    @Test("Refresh fetches every portrait path and stores bytes for every person")
    func refreshStoresAPortraitForEveryPerson() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }

        try await harness.store.refresh()

        #expect(Set(harness.api.fetchedPortraitPaths) == Set(fixture.persons.map(\.portraitUrl)))
        for person in fixture.persons {
            #expect(await harness.portraits.data(for: person.id) == portrait)
        }
    }

    @Test("One failing portrait download leaves the refresh and the other portraits intact")
    func oneFailingPortraitDownloadDoesNotFailTheRefresh() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let failing = try #require(fixture.persons.first)
        harness.api.portraitResults = [failing.portraitUrl: .failure(AppError.network(statusCode: 404))]

        try await harness.store.refresh()

        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 16)
        #expect(stored.contains { $0.id == failing.id })
        #expect(await harness.portraits.data(for: failing.id) == nil)
        for person in fixture.persons.dropFirst() {
            #expect(await harness.portraits.data(for: person.id) == portrait)
        }
    }

    @Test("A portrait that is already stored is not fetched again on the next refresh")
    func anAlreadyStoredPortraitIsNotFetchedAgain() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }

        try await harness.store.refresh()
        #expect(harness.api.fetchedPortraitPaths.count == 16)
        try await harness.store.refresh()

        #expect(harness.api.fetchedPortraitPaths.count == 16)
    }

    @Test("Loading a profile fills the profile fields on that row and leaves the count alone")
    func loadingAProfileFillsTheProfileFieldsOnThatRow() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let profile = try fixtureProfile()
        harness.api.profileResults = [profile.summary.id: .success(profile)]

        try await harness.store.refresh()
        try await harness.store.loadProfile(id: profile.summary.id)

        let stored = try #require(try storedProfile(for: profile.summary.id, in: harness.container))
        #expect(stored.hasProfile)
        #expect(stored.occupation == profile.occupation)
        #expect(stored.biography == profile.biography)
        #expect(stored.relatives.map(\.id) == profile.relatives.map(\.id))
        #expect(stored.sources.count == profile.sources.count)
        #expect(try storedPersons(in: harness.container).count == 16)
    }

    @Test("A refresh after a profile load leaves the profile fields in place")
    func aRefreshAfterAProfileLoadKeepsTheProfileFields() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let profile = try fixtureProfile()
        harness.api.profileResults = [profile.summary.id: .success(profile)]

        try await harness.store.refresh()
        try await harness.store.loadProfile(id: profile.summary.id)
        try await harness.store.refresh()

        let stored = try #require(try storedProfile(for: profile.summary.id, in: harness.container))
        #expect(stored.hasProfile)
        #expect(stored.biography == profile.biography)
        #expect(stored.relatives.count == profile.relatives.count)
    }

    @Test("Loading a profile for a person the store has never seen inserts that row")
    func loadingAProfileForAnUnknownPersonInsertsThatRow() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let profile = try fixtureProfile()
        harness.api.profileResults = [profile.summary.id: .success(profile)]

        try await harness.store.loadProfile(id: profile.summary.id)

        let stored = try storedPersons(in: harness.container)
        #expect(stored.count == 1)
        #expect(stored.first?.id == profile.summary.id)
        #expect(try storedProfile(for: profile.summary.id, in: harness.container)?.hasProfile == true)
    }

    @Test("A failing profile fetch rethrows and leaves the stored row without a profile")
    func aFailingProfileFetchLeavesTheStoredRowUntouched() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let wanted = try #require(fixture.persons.first)
        harness.api.profileResults = [wanted.id: .failure(AppError.network(statusCode: 500))]

        try await harness.store.refresh()
        await #expect(throws: AppError.network(statusCode: 500)) {
            try await harness.store.loadProfile(id: wanted.id)
        }

        let stored = try #require(try storedProfile(for: wanted.id, in: harness.container))
        #expect(!stored.hasProfile)
        #expect(stored.biography == nil)
        #expect(try storedPersons(in: harness.container).count == 16)
    }

    @Test("Loading a profile downloads and stores the portrait for that person")
    func loadingAProfileStoresThePortrait() async throws {
        let fixture = try fixtureResponse()
        let harness = try makeHarness(returning: fixture)
        defer { removeDirectory(harness.directory) }
        let profile = try fixtureProfile()
        harness.api.profileResults = [profile.summary.id: .success(profile)]

        try await harness.store.loadProfile(id: profile.summary.id)

        #expect(harness.api.fetchedProfileIDs == [profile.summary.id])
        #expect(harness.api.fetchedPortraitPaths == [profile.summary.portraitUrl])
        #expect(await harness.portraits.data(for: profile.summary.id) == portrait)
    }
}
