//
//  AppError.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation

enum AppError: LocalizedError, Equatable {
    case network(statusCode: Int?)
    case decoding
    case storage

    var errorDescription: String? {
        switch self {
        case let .network(statusCode):
            if let statusCode {
                return "The server returned status \(statusCode). Please try again."
            }
            return "Could not reach the server. Please check your connection."
        case .decoding:
            return "The server response could not be read."
        case .storage:
            return "The family list could not be saved to this device."
        }
    }
}
