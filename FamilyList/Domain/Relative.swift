//
//  Relative.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

enum Relationship: String, Codable {
    case father
    case mother
    case spouse
    case son
    case daughter
}

struct Relative: Codable, Equatable, Identifiable {
    let id: String
    let relationship: Relationship
    let givenName: String
    let surname: String
    let birthYear: Int
    let deathYear: Int?

    var displayName: String {
        [givenName, surname].filter { !$0.isEmpty }.joined(separator: " ")
    }
}
