//
//  ContentView.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Pokémon", systemImage: "photo.on.rectangle") {
                PokemonListView()
            }
            Tab("Playground", systemImage: "memorychip") {
                MemoryDemoView()
            }
        }
    }
}

#Preview {
    ContentView()
}
