//
//  PersonTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation
import SwiftData
import Testing

@Suite("Person")
struct PersonTests {
    @Test("displayName joins the given name and surname")
    func displayNameJoinsBothParts() {
        let person = PersonFixtures.makePerson()

        #expect(person.displayName == "Ezra Whitcomb")
    }

    @Test("displayName omits the separator when the surname is empty")
    func displayNameWithEmptySurnameHasNoTrailingSpace() {
        let person = PersonFixtures.makePerson(surname: "")

        #expect(person.displayName == "Ezra")
    }

    @Test("A living person round trips through an in memory container")
    func livingPersonRoundTripsThroughInMemoryContainer() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Person.self, configurations: configuration)
        let context = ModelContext(container)
        let inserted = PersonFixtures.makePerson(id: "P3BN-5XC", living: true, death: nil)
        context.insert(inserted)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Person>())

        #expect(fetched.count == 1)
        #expect(fetched.first?.id == "P3BN-5XC")
        #expect(fetched.first?.birth == inserted.birth)
        #expect(fetched.first?.death == nil)
    }
}
