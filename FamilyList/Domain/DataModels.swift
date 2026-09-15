//
//  DataModels.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import SwiftData

typealias FamilyListSchema = FamilyListSchemaV1
typealias Person = FamilyListSchema.Person

enum FamilyListSchemaV1: VersionedSchema {
    static let models: [any PersistentModel.Type] = [Person.self]
    static let versionIdentifier = Schema.Version(1, 0, 0)
}
