//
//  PersonListView.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import SwiftData
import SwiftUI

struct PersonListView: View {
    @Environment(PersonListViewModel.self)
    private var viewModel
    @Query(sort: [SortDescriptor(\Person.surname), SortDescriptor(\Person.givenName)])
    private var people: [Person]

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            List(viewModel.filtered(people)) { person in
                NavigationLink(value: person.id) {
                    PersonRow(person: person, refreshing: viewModel.isRefreshing)
                }
            }
            .navigationTitle("Family")
            .navigationDestination(for: String.self) { id in
                PersonProfileView(id: id, store: viewModel.store)
            }
            .searchable(text: $viewModel.searchText)
            .refreshable { await viewModel.refresh() }
            .task { await viewModel.refresh() }
            .overlay { emptyState }
            .alert(
                isPresented: Binding(get: { viewModel.error != nil }, set: { if !$0 { viewModel.error = nil } }),
                error: viewModel.error
            ) {
                Button("OK") {}
            }
        }
    }

    @ViewBuilder private var emptyState: some View {
        if people.isEmpty {
            if viewModel.isRefreshing {
                ProgressView()
            } else {
                ContentUnavailableView("No People", systemImage: "person.2",
                                       description: Text("Pull to refresh once you are online."))
            }
        } else if viewModel.filtered(people).isEmpty {
            ContentUnavailableView.search
        }
    }
}

@MainActor
private func previewList() -> some View {
    do {
        let container = try ModelContainer.preview
        let portraits = PortraitStore(directory: FileManager.default.temporaryDirectory)
        let store = PersonStore(modelContainer: container, api: PersonAPIClient(), portraits: portraits)
        return AnyView(PersonListView()
            .modelContainer(container)
            .environment(PersonListViewModel(store: store))
            .environment(\.portraitStore, portraits))
    } catch {
        return AnyView(Text("The preview container could not be built."))
    }
}

#Preview { previewList() }
