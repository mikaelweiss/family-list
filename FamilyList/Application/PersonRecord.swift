//
//  PersonRecord.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

struct PersonListResponse: Decodable {
    let updated: String
    let count: Int
    let persons: [PersonRecord]
}

struct PersonRecord: Decodable {
    struct NameRecord: Decodable {
        let given: String
        let surname: String
    }

    let id: String
    let name: NameRecord
    let sex: Sex
    let living: Bool
    let birth: LifeEvent
    let death: LifeEvent?
    let portraitUrl: String
}

extension PersonRecord {
    func apply(to person: Person) {
        person.givenName = name.given
        person.surname = name.surname
        person.sex = sex
        person.living = living
        person.birth = birth
        person.death = death
        person.portraitPath = portraitUrl
    }
}

extension Person {
    convenience init(record: PersonRecord) {
        self.init(
            id: record.id,
            givenName: record.name.given,
            surname: record.name.surname,
            sex: record.sex,
            living: record.living,
            birth: record.birth,
            death: record.death,
            portraitPath: record.portraitUrl
        )
    }
}
