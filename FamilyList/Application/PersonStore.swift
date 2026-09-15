//
//  PersonStore.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import Foundation
import SwiftData

/// The dependencies are injected, so the actor conforms to ModelActor by hand: the macro writes an initializer that
/// takes the container alone and leaves them unset.
actor PersonStore: ModelActor {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let api: PersonAPI
    private let portraits: PortraitStore

    init(modelContainer: ModelContainer, api: PersonAPI, portraits: PortraitStore) {
        self.modelContainer = modelContainer
        modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
        self.api = api
        self.portraits = portraits
    }

    func refresh() async throws(AppError) {
        let response = try await api.fetchPersons()
        let deletedIDs = try replaceStoredPersons(with: response.persons)
        await downloadMissingPortraits(for: response.persons)
        await removePortraits(for: deletedIDs)
    }

    private func replaceStoredPersons(with records: [PersonRecord]) throws(AppError) -> [String] {
        let stored: [Person]
        do {
            stored = try modelContext.fetch(FetchDescriptor<Person>())
        } catch {
            Log.storage.error("Fetching the stored family list failed: \(error.localizedDescription)")
            throw AppError.storage
        }
        var absent = Dictionary(stored.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var inserted = 0
        var updated = 0
        for record in records {
            if let person = absent.removeValue(forKey: record.id) {
                record.apply(to: person)
                updated += 1
            } else {
                modelContext.insert(Person(record: record))
                inserted += 1
            }
        }
        for person in absent.values {
            modelContext.delete(person)
        }
        do {
            try modelContext.save()
        } catch {
            Log.storage.error("Saving the refreshed family list failed: \(error.localizedDescription)")
            throw AppError.storage
        }
        Log.storage.info("Refresh inserted \(inserted), updated \(updated), deleted \(absent.count)")
        return Array(absent.keys)
    }

    private func downloadMissingPortraits(for records: [PersonRecord]) async {
        let api = api
        let portraits = portraits
        await withTaskGroup(of: Void.self) { group in
            for record in records {
                // Only a missing portrait is fetched: a portrait changed on the server is not a case this app handles.
                guard await portraits.data(for: record.id) == nil else { continue }
                let id = record.id
                let path = record.portraitUrl
                group.addTask {
                    do {
                        let data = try await api.fetchPortrait(path: path)
                        try await portraits.store(data, for: id)
                    } catch {
                        Log.storage.error("Downloading portrait \(id) failed: \(error.localizedDescription)")
                    }
                }
            }
        }
    }

    private func removePortraits(for ids: [String]) async {
        for id in ids {
            do {
                try await portraits.remove(for: id)
            } catch {
                Log.storage.error("Removing portrait \(id) failed: \(error.localizedDescription)")
            }
        }
    }
}
