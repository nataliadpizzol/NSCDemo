//
//  MemoryDemoView.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import SwiftUI

/// An interactive playground for the same `NSCache` the Pokémon list uses.
struct MemoryDemoView: View {
    /// The shared cache behind every image in the app.
    private let handler = ImageHandler.shared

    /// Mirrors ``ImageHandler/countLimit``. `0` means no limit.
    @State private var countLimit = ImageHandler.shared.countLimit

    /// Mirrors ``ImageHandler/totalCostLimit`` in megabytes. `0` means no limit.
    @State private var costLimitMB = ImageHandler.shared.totalCostLimit / 1_000_000

    var body: some View {
        // Reading `events` makes the view refresh whenever the cache changes.
        let events = handler.events
        let cached = (1...PokemonPage.defaultLimit).compactMap { id in
            handler.cachedImage(for: Pokemon.artworkURL(id: id)).map { (id: id, image: $0) }
        }
        let totalMB = Double(cached.map { ImageHandler.cost(of: $0.image) }.reduce(0, +)) / 1_000_000

        NavigationStack {
            List {
                Section {
                    LabeledContent("Cached images", value: "\(cached.count)")
                    LabeledContent("Total cost", value: totalMB.formatted(.number.precision(.fractionLength(1))) + " MB")
                } footer: {
                    Text("This is the same NSCache the Pokémon tab uses. Scroll the list to fill it.")
                }

                Section("Limits (0 = no limit)") {
                    Stepper("countLimit = \(countLimit)", value: $countLimit, in: 0...PokemonPage.defaultLimit, step: 5)
                        .onChange(of: countLimit) { handler.countLimit = countLimit }
                    Stepper("totalCostLimit = \(costLimitMB) MB", value: $costLimitMB, in: 0...100, step: 5)
                        .onChange(of: costLimitMB) { handler.totalCostLimit = costLimitMB * 1_000_000 }
                }

                Section {
                    if cached.isEmpty {
                        Text("Empty").foregroundStyle(.secondary)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))]) {
                            ForEach(cached, id: \.id) { entry in
                                Button {
                                    handler.removeImage(for: Pokemon.artworkURL(id: entry.id))
                                } label: {
                                    Image(uiImage: entry.image).resizable().scaledToFit()
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Remove Pokémon #\(entry.id) from cache")
                            }
                        }
                    }
                    Button("Remove all objects", role: .destructive) { handler.removeAll() }
                } header: {
                    Text("In cache now")
                } footer: {
                    Text("Tap an image to remove it.")
                }

                Section("Events") {
                    ForEach(Array(events.enumerated()), id: \.offset) { Text($0.element).font(.callout.monospaced()) }
                }
            }
            .navigationTitle("NSCache Playground")
        }
    }
}

#Preview {
    MemoryDemoView()
}
