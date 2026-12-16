//
//  PokemonListView.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import SwiftUI

/// A scrollable list of Pokémon fetched from the network.
struct PokemonListView: View {
    /// The Pokémon currently displayed. Empty until the first fetch completes.
    @State private var pokemon: [Pokemon] = []

    /// A user-facing description of the most recent load failure, if any.
    @State private var error: String?

    /// Identity applied to the list. Assigning a new value tears down and
    /// recreates all rows so their images are requested again.
    @State private var reloadID = UUID()

    var body: some View {
        NavigationStack {
            List(pokemon) { p in
                NavigationLink(value: p) {
                    HStack {
                        AsyncImageView(url: p.imageURL)
                            .frame(width: 56, height: 56)
                        VStack(alignment: .leading) {
                            Text("#\(p.id)")
                            Text((p.name.capitalized))
                        }
                    }
                }
            }
            .id(reloadID)
            .overlay {
                if let error {
                    ContentUnavailableView(
                        "Couldn't load Pokémon",
                        systemImage: "wifi.slash",
                        description: Text(error)
                    )
                } else if pokemon.isEmpty {
                    ProgressView()
                }
            }
            .navigationTitle("Pokémon")
            .navigationDestination(for: Pokemon.self) { PokemonDetailView(pokemon: $0) }
            .toolbar {
                @Bindable var handler = ImageHandler.shared
                Toggle("Slow network", systemImage: "tortoise", isOn: $handler.slowNetwork)
                Button("Clear cache", systemImage: "trash") {
                    ImageHandler.shared.removeAll()
                    reloadID = UUID()
                }
            }
            .task {
                do { pokemon = try await PokemonPage.fetch() } catch { self.error = error.localizedDescription }
            }
        }
    }
}

#Preview {
    PokemonListView()
}
