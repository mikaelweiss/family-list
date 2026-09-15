//
//  LifespanTests.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Testing

@Suite("Lifespan")
struct LifespanTests {
    @Test("Both years present read as a range")
    func bothYearsPresentReadAsARange() {
        #expect(Lifespan.text(birthYear: 1838, deathYear: 1903) == "1838 to 1903")
    }

    @Test("A missing death year reads as the birth year alone")
    func aMissingDeathYearReadsAsTheBirthYearAlone() {
        #expect(Lifespan.text(birthYear: 1931, deathYear: nil) == "Born 1931")
    }
}
