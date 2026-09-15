//
//  PortraitView.swift
//  FamilyList
//
//  Created by Mikael Weiss on 9/14/26.
//  Copyright © 2026 Mikael Weiss. All rights reserved.
//

import SwiftUI

struct PortraitView: View {
    let id: String
    let name: String
    let refreshing: Bool
    var size: CGFloat = 44

    @Environment(\.portraitStore)
    private var portraits
    @State private var image: UIImage?

    var body: some View {
        content
            .task(id: LoadKey(id: id, refreshing: refreshing)) {
                image = await portraits.data(for: id).flatMap(UIImage.init)
            }
    }

    @ViewBuilder private var content: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(.circle)
                .accessibilityLabel("Portrait of \(name)")
        } else {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.secondary)
                .frame(width: size, height: size)
                .clipShape(.circle)
                .accessibilityLabel("Portrait of \(name)")
        }
    }
}

/// A portrait downloaded during a refresh must appear when the refresh ends, so the task reruns when refreshing flips.
private struct LoadKey: Hashable {
    let id: String
    let refreshing: Bool
}
