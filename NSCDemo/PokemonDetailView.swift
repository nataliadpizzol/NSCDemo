//
//  PokemonDetailView.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import SwiftUI

/// A view that shows the details of a single Pokémon.
struct PokemonDetailView: View {
    /// The Pokémon whose details the view shows.
    let pokemon: Pokemon

    var body: some View {
        VStack {
            AsyncImageView(url: pokemon.imageURL)
                .frame(maxWidth: 300, maxHeight: 300)
            Text(pokemon.name.capitalized)
                .font(.largeTitle)
                .bold()
            Text("#\(pokemon.id)")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    PokemonDetailView(
        pokemon: Pokemon(
            name: "pikachu",
            url: URL(string: "https://pokeapi.co/api/v2/pokemon/25/")!
        )
    )
}
