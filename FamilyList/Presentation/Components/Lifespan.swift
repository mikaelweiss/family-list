//
//  Lifespan.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

enum Lifespan {
    static func text(birthYear: Int, deathYear: Int?) -> String {
        guard let deathYear else { return "Born \(birthYear)" }
        return "\(birthYear) to \(deathYear)"
    }
}
