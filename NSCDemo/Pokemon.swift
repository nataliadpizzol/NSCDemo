//
//  Pokemon.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import Foundation

struct Pokemon: Decodable, Identifiable, Hashable {
    let name: String
    let url: URL

    /// PokéAPI list entries end in ".../pokemon/{id}/".
    var id: Int { Int(url.lastPathComponent) ?? 0 }

    var imageURL: URL { Self.artworkURL(id: id) }

    /// The official artwork for a Pokémon ID, also used as its ``ImageHandler`` cache key.
    static func artworkURL(id: Int) -> URL {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png")!
    }
}
