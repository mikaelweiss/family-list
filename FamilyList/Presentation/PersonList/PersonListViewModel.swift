//
//  PersonListViewModel.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation
import Observation

@MainActor
@Observable
final class PersonListViewModel {
    var searchText = ""
    private(set) var isRefreshing = false
    var error: AppError?

    private let store: PersonStore

    init(store: PersonStore) {
        self.store = store
    }

    func refresh() async {
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            try await store.refresh()
            error = nil
        } catch {
            Log.view.error("Refreshing the family list failed: \(error.localizedDescription)")
            self.error = error
        }
    }

    func filtered(_ people: [Person]) -> [Person] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return people }
        return people.filter {
            $0.givenName.localizedStandardContains(query) || $0.surname.localizedStandardContains(query)
        }
    }
}
