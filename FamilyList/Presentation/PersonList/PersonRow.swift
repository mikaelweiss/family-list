//
//  PersonRow.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import SwiftUI

struct PersonRow: View {
    let person: Person
    let refreshing: Bool

    var body: some View {
        HStack(spacing: 12) {
            PortraitView(id: person.id, name: person.displayName, refreshing: refreshing)
            VStack(alignment: .leading, spacing: 2) {
                Text(person.displayName)
                    .font(.body)
                Text(lifespan)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(person.birth.place)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
    }

    private var lifespan: String {
        guard let death = person.death else { return "Born \(person.birth.year)" }
        return "\(person.birth.year) to \(death.year)"
    }
}
