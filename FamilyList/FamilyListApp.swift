//
//  FamilyListApp.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import SwiftData
import SwiftUI

@main
struct FamilyListApp: App {
    @State private var viewModel: PersonListViewModel
    private let container: ModelContainer
    private let portraits: PortraitStore

    init() {
        container = Self.makeContainer()
        portraits = Self.makePortraitStore()
        let store = PersonStore(modelContainer: container, api: PersonAPIClient(), portraits: portraits)
        _viewModel = State(initialValue: PersonListViewModel(store: store))
    }

    var body: some Scene {
        WindowGroup {
            PersonListView()
        }
        .modelContainer(container)
        .environment(viewModel)
        .environment(\.portraitStore, portraits)
    }

    private static func makeContainer() -> ModelContainer {
        do {
            return try ModelContainer(for: Schema(FamilyListSchema.models))
        } catch {
            Log.storage.error("Creating the persistent container failed: \(error.localizedDescription)")
        }
        do {
            return try ModelContainer(
                for: Schema(FamilyListSchema.models),
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        } catch {
            fatalError("Creating an in-memory container failed: \(error.localizedDescription)")
        }
    }

    private static func makePortraitStore() -> PortraitStore {
        do {
            return try PortraitStore(directory: PortraitStore.defaultDirectory)
        } catch {
            Log.storage.error("Creating the portrait directory failed: \(error.localizedDescription)")
            return PortraitStore(directory: FileManager.default.temporaryDirectory)
        }
    }
}

extension EnvironmentValues {
    @Entry var portraitStore = PortraitStore(directory: FileManager.default.temporaryDirectory)
}
