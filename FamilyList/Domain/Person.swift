//
//  Person.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation
import SwiftData

enum Sex: String, Codable {
    case male
    case female
}

struct LifeEvent: Codable, Equatable {
    let date: String
    let year: Int
    let place: String
}

extension FamilyListSchemaV1 {
    @Model
    final class Person {
        @Attribute(.unique)
        var id: String
        var givenName: String
        var surname: String
        var sex: Sex
        var living: Bool
        var birth: LifeEvent
        var death: LifeEvent?
        var portraitPath: String

        var displayName: String {
            [givenName, surname].filter { !$0.isEmpty }.joined(separator: " ")
        }

        init(
            id: String,
            givenName: String,
            surname: String,
            sex: Sex,
            living: Bool,
            birth: LifeEvent,
            death: LifeEvent?,
            portraitPath: String
        ) {
            self.id = id
            self.givenName = givenName
            self.surname = surname
            self.sex = sex
            self.living = living
            self.birth = birth
            self.death = death
            self.portraitPath = portraitPath
        }
    }
}
