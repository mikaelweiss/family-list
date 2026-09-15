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
}
