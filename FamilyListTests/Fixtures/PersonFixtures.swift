//
//  PersonFixtures.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

@testable import FamilyList
import Foundation

enum PersonFixtures {
    static func makePerson(
        id: String = "L4RX-9FT",
        givenName: String = "Ezra",
        surname: String = "Whitcomb",
        living: Bool = false,
        death: LifeEvent? = LifeEvent(
            date: "3 November 1941",
            year: 1941,
            place: "Ogden, Weber, Utah, United States"
        )
    ) -> Person {
        Person(
            id: id,
            givenName: givenName,
            surname: surname,
            sex: .male,
            living: living,
            birth: LifeEvent(
                date: "12 March 1868",
                year: 1868,
                place: "Nauvoo, Hancock, Illinois, United States"
            ),
            death: death,
            portraitPath: "portraits/L4RX-9FT.jpg"
        )
    }
}
