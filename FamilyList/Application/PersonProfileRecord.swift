//
//  PersonProfileRecord.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

struct RelativeRecord: Decodable {
    let id: String
    let relationship: Relationship
    let name: PersonRecord.NameRecord
    let birthYear: Int
    let deathYear: Int?
}

struct SourceRecord: Decodable {
    let title: String
    let citation: String
}

struct PersonProfileRecord: Decodable {
    let summary: PersonRecord
    let occupation: String?
    let biography: String
    let relatives: [RelativeRecord]
    let sources: [SourceRecord]

    private enum CodingKeys: String, CodingKey {
        case occupation
        case biography
        case relatives
        case sources
    }

    init(from decoder: any Decoder) throws {
        summary = try PersonRecord(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        occupation = try container.decodeIfPresent(String.self, forKey: .occupation)
        biography = try container.decode(String.self, forKey: .biography)
        relatives = try container.decode([RelativeRecord].self, forKey: .relatives)
        sources = try container.decode([SourceRecord].self, forKey: .sources)
    }
}

extension PersonProfileRecord {
    func apply(to person: Person) {
        summary.apply(to: person)
        person.occupation = occupation
        person.biography = biography
        person.relatives = relatives.map {
            Relative(
                id: $0.id,
                relationship: $0.relationship,
                givenName: $0.name.given,
                surname: $0.name.surname,
                birthYear: $0.birthYear,
                deathYear: $0.deathYear
            )
        }
        person.sources = sources.map { Source(title: $0.title, citation: $0.citation) }
    }
}

extension Person {
    convenience init(profile: PersonProfileRecord) {
        self.init(record: profile.summary)
        profile.apply(to: self)
    }
}
