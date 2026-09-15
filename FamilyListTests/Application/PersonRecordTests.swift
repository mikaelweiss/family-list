//
//  PersonRecordTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import Testing

@Suite("PersonRecord")
struct PersonRecordTests {
    private func decodeList() throws -> PersonListResponse {
        try JSONDecoder().decode(PersonListResponse.self, from: Fixtures.data(named: "persons"))
    }

    private func decodeProfile() throws -> PersonProfileRecord {
        try JSONDecoder().decode(PersonProfileRecord.self, from: Fixtures.data(named: "person"))
    }

    @Test("The list fixture decodes to as many persons as its count field claims")
    func listDecodesToTheCountItReports() throws {
        let response = try decodeList()

        #expect(response.count == 16)
        #expect(response.persons.count == response.count)
    }

    @Test("Exactly one person in the list is living and that person has no death")
    func onlyLivingPersonHasNoDeath() throws {
        let response = try decodeList()

        let living = response.persons.filter(\.living)

        #expect(living.count == 1)
        let onlyLiving = try #require(living.first)
        #expect(onlyLiving.death == nil)
    }

    @Test("Every portrait url is a non empty relative path")
    func everyPortraitUrlIsRelative() throws {
        let response = try decodeList()

        for person in response.persons {
            #expect(!person.portraitUrl.isEmpty)
            #expect(!person.portraitUrl.hasPrefix("http"))
        }
    }

    @Test("An imprecise birth date keeps its display text while the year stays a number")
    func impreciseBirthDateKeepsItsDisplayText() throws {
        let response = try decodeList()

        let amos = try #require(response.persons.first { $0.id == "M2KD-7QP" })

        #expect(amos.birth.date == "about 1838")
        #expect(amos.birth.year == 1838)
    }

    @Test("The single person fixture decodes even though it carries fields the record ignores")
    func singlePersonFixtureDecodesAndIgnoresExtraFields() throws {
        let record = try JSONDecoder().decode(PersonRecord.self, from: Fixtures.data(named: "person"))

        let response = try decodeList()
        let firstInList = try #require(response.persons.first)

        #expect(record.id == firstInList.id)
    }

    @Test("Building a person from a record copies every field")
    func buildingAPersonFromARecordCopiesEveryField() throws {
        let response = try decodeList()
        let record = try #require(response.persons.first)

        let person = Person(record: record)

        #expect(person.id == record.id)
        #expect(person.displayName == "Hannah Ainsley")
        #expect(person.sex == record.sex)
        #expect(person.living == record.living)
        #expect(person.birth == record.birth)
        #expect(person.death == record.death)
        #expect(person.portraitPath == record.portraitUrl)
    }

    @Test("Applying a record overwrites the stored fields and leaves the id alone")
    func applyingARecordLeavesTheIdAlone() throws {
        let response = try decodeList()
        let record = try #require(response.persons.first { $0.id == "P3BN-5XC" })
        let person = PersonFixtures.makePerson()

        record.apply(to: person)

        #expect(person.id == "L4RX-9FT")
        #expect(person.surname == "Lindqvist")
        #expect(person.death == nil)
    }

    @Test("The single person fixture decodes as a profile with its occupation, biography, relatives and sources")
    func singlePersonFixtureDecodesAsAProfile() throws {
        let profile = try decodeProfile()

        let response = try decodeList()
        let firstInList = try #require(response.persons.first)

        #expect(profile.summary.id == firstInList.id)
        #expect(profile.occupation == nil)
        #expect(profile.biography.hasPrefix("Married Bartholomew Whitcomb"))
        #expect(profile.relatives.count == 2)
        #expect(profile.relatives.map(\.id) == ["T6HV-2CZ", "M2KD-7QP"])
        #expect(profile.relatives.map(\.relationship) == [.spouse, .son])
        #expect(profile.sources.isEmpty)
    }

    @Test("Building a person from a profile marks it as having a profile and copies every profile field")
    func buildingAPersonFromAProfileCopiesEveryProfileField() throws {
        let profile = try decodeProfile()

        let person = Person(profile: profile)

        #expect(person.hasProfile)
        #expect(person.id == profile.summary.id)
        #expect(person.occupation == profile.occupation)
        #expect(person.biography == profile.biography)
        #expect(person.relatives.map(\.id) == profile.relatives.map(\.id))
        #expect(person.relatives.first?.displayName == "Bartholomew Whitcomb")
        #expect(person.sources.count == profile.sources.count)
    }

    @Test("A relative whose relationship is not one this app knows fails to decode")
    func anUnrecognisedRelationshipFailsToDecode() throws {
        let fixture = try #require(String(bytes: Fixtures.data(named: "person"), encoding: .utf8))
        let altered = Data(fixture.replacingOccurrences(of: "spouse", with: "cousin").utf8)

        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(PersonProfileRecord.self, from: altered)
        }
    }
}
