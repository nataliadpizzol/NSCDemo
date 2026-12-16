//
//  PokemonPage.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import Foundation

/// A single page of results returned by the PokéAPI Pokémon list endpoint.
struct PokemonPage: Decodable {
    /// The Pokémon entries in this page of results.
    let results: [Pokemon]

    /// How many Pokémon the app shows: the original generation.
    static let defaultLimit = 151

    /// Fetches a list of Pokémon from the PokéAPI.
    ///
    /// - Parameter limit: The maximum number of Pokémon to request. The default
    ///   is `151`, which covers the original generation.
    /// - Returns: The Pokémon returned by the API, in API order.
    /// - Throws: A `URLError` if the network request fails, or a
    ///   `DecodingError` if the response can't be decoded.
    static func fetch(limit: Int = defaultLimit) async throws -> [Pokemon] {
        let url = URL(string: "https://pokeapi.co/api/v2/pokemon?limit=\(limit)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(PokemonPage.self, from: data).results
    }
}
