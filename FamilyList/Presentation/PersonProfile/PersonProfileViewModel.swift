//
//  PersonProfileViewModel.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation
import Observation

@MainActor
@Observable
final class PersonProfileViewModel {
    let id: String
    private(set) var isLoading = false
    var error: AppError?

    private let store: PersonStore

    init(id: String, store: PersonStore) {
        self.id = id
        self.store = store
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await store.loadProfile(id: id)
            error = nil
        } catch {
            Log.view.error("Loading the profile for \(self.id) failed: \(error.localizedDescription)")
            self.error = error
        }
    }
}
