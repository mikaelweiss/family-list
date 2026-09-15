//
//  Fixtures.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

private final class FixtureBundleToken {}

enum FixtureError: LocalizedError {
    case missingResource(name: String)

    var errorDescription: String? {
        switch self {
        case let .missingResource(name):
            "The test bundle has no fixture named \(name).json."
        }
    }
}

enum Fixtures {
    static func data(named name: String) throws -> Data {
        let bundle = Bundle(for: FixtureBundleToken.self)
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            throw FixtureError.missingResource(name: name)
        }
        return try Data(contentsOf: url)
    }
}
