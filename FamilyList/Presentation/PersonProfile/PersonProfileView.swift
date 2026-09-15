//
//  PersonProfileView.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import SwiftData
import SwiftUI

struct PersonProfileView: View {
    @State private var viewModel: PersonProfileViewModel
    @Query private var people: [Person]

    init(id: String, store: PersonStore) {
        _viewModel = State(initialValue: PersonProfileViewModel(id: id, store: store))
        _people = Query(filter: #Predicate<Person> { $0.id == id })
    }

    var body: some View {
        content
            .navigationTitle(people.first?.displayName ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .task(id: viewModel.id) { await viewModel.load() }
    }

    @ViewBuilder private var content: some View {
        if let person = people.first {
            profile(for: person)
        } else if viewModel.isLoading {
            ProgressView()
        } else {
            ContentUnavailableView {
                Label("Profile Unavailable", systemImage: "wifi.exclamationmark")
            } description: {
                Text(viewModel.error?.errorDescription ?? "This profile is not on this device yet.")
            } actions: {
                retryButton
            }
        }
    }

    private var retryButton: some View {
        Button("Retry") { Task { await viewModel.load() } }
    }

    private func profile(for person: Person) -> some View {
        List {
            Section { header(for: person) }
            Section("Birth") {
                Text(person.birth.date)
                Text(person.birth.place)
            }
            Section("Death") {
                if let death = person.death {
                    Text(death.date)
                    Text(death.place)
                } else {
                    Text("Living")
                }
            }
            if let occupation = person.occupation {
                Section("Occupation") { Text(occupation) }
            }
            biography(for: person)
            Section("Relatives") {
                ForEach(person.relatives) { relative in
                    NavigationLink(value: relative.id) {
                        DetailRow(title: relative.displayName,
                                  caption: relative.relationship.rawValue.capitalized,
                                  detail: Lifespan.text(birthYear: relative.birthYear, deathYear: relative.deathYear))
                    }
                }
            }
            if !person.sources.isEmpty {
                Section("Sources") {
                    ForEach(person.sources, id: \.citation) { source in
                        DetailRow(title: source.title, detail: source.citation)
                    }
                }
            }
            failureFooter(for: person)
        }
    }

    private func header(for person: Person) -> some View {
        VStack(spacing: 8) {
            PortraitView(id: person.id, name: person.displayName, refreshing: viewModel.isLoading, size: 120)
            Text(person.displayName)
                .font(.title2)
                .bold()
            Text(Lifespan.text(birthYear: person.birth.year, deathYear: person.death?.year))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func biography(for person: Person) -> some View {
        if let biography = person.biography {
            Section("Biography") { Text(biography) }
        } else if viewModel.isLoading {
            Section { ProgressView() }
        }
    }

    @ViewBuilder
    private func failureFooter(for person: Person) -> some View {
        if !person.hasProfile, let description = viewModel.error?.errorDescription {
            Section {
                Text(description)
                retryButton
            }
        }
    }
}

private struct DetailRow: View {
    let title: String
    var caption: String?
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let caption {
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(title)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

@MainActor
private func previewProfile() -> some View {
    do {
        let container = try ModelContainer.preview
        let portraits = PortraitStore(directory: FileManager.default.temporaryDirectory)
        let store = PersonStore(modelContainer: container, api: PersonAPIClient(), portraits: portraits)
        return AnyView(NavigationStack { PersonProfileView(id: "R9PJ-5MX", store: store) }
            .modelContainer(container)
            .environment(\.portraitStore, portraits))
    } catch {
        return AnyView(Text("The preview container could not be built."))
    }
}

#Preview { previewProfile() }
