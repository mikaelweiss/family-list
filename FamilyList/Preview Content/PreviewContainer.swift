//
//  PreviewContainer.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation
import SwiftData

extension ModelContainer {
    @MainActor static var preview: ModelContainer {
        get throws {
            let container = try ModelContainer(
                for: Schema(FamilyListSchema.models),
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            for person in samplePeople {
                container.mainContext.insert(person)
            }
            try container.mainContext.save()
            return container
        }
    }

    private static var samplePeople: [Person] {
        [
            Person(
                id: "R9PJ-5MX",
                givenName: "Hannah",
                surname: "Ainsley",
                sex: .female,
                living: false,
                birth: LifeEvent(date: "about 1814", year: 1814, place: "Whitby, Yorkshire, England"),
                death: LifeEvent(date: "29 September 1888", year: 1888, place: "Lancaster, Pennsylvania, United States"),
                portraitPath: "portraits/R9PJ-5MX.jpg",
                occupation: "Milliner",
                biography: "Married Bartholomew Whitcomb at St Mary's, Whitby. "
                    + "Bore nine children, of whom four survived to adulthood.",
                relatives: [
                    Relative(
                        id: "K7LF-4DW",
                        relationship: .spouse,
                        givenName: "Rosalie",
                        surname: "Beauchemin",
                        birthYear: 1819,
                        deathYear: 1891
                    ),
                    Relative(
                        id: "P3BN-5XC",
                        relationship: .daughter,
                        givenName: "Ingrid",
                        surname: "Lindqvist",
                        birthYear: 1931,
                        deathYear: nil
                    ),
                ],
                sources: [
                    Source(
                        title: "Parish register, St Mary's, Whitby",
                        citation: "Yorkshire Parish Registers, 1538 to 1900, page 214, entry 7."
                    ),
                ]
            ),
            Person(
                id: "K7LF-4DW",
                givenName: "Rosalie",
                surname: "Beauchemin",
                sex: .female,
                living: false,
                birth: LifeEvent(date: "2 May 1819", year: 1819, place: "Trois-Rivieres, Quebec, Canada"),
                death: LifeEvent(date: "1891", year: 1891, place: "Lyon, Rhone, France"),
                portraitPath: "portraits/K7LF-4DW.jpg"
            ),
            Person(
                id: "P3BN-5XC",
                givenName: "Ingrid",
                surname: "Lindqvist",
                sex: .female,
                living: true,
                birth: LifeEvent(date: "1931", year: 1931, place: "Manchester, Lancashire, England"),
                death: nil,
                portraitPath: "portraits/P3BN-5XC.jpg"
            ),
        ]
    }
}
