//
//  AsyncImageView.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import SwiftUI

/// A view that asynchronously loads and displays a remote image, indicating
/// if it was served from the cache or fetched from the network.
struct AsyncImageView: View {
    /// The remote location of the image to display.
    let url: URL

    /// The loaded image, or `nil` while loading or after a failure.
    @State private var image: UIImage?

    /// If the current ``image`` was retrieved from the cache.
    @State private var fromCache = false

    /// If the most recent load attempt failed.
    @State private var failed = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                Text(fromCache ? "cache" : "network")
                    .font(.caption)
                    .padding(.horizontal, 4)
                    .background(fromCache ? Color.green : Color.orange, in: .capsule)
                    .foregroundStyle(.white)
            } else if failed {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
            } else {
                ProgressView()
            }
        }
        .task(id: url) {
            if let cached = ImageHandler.shared.cachedImage(for: url) {
                image = cached
                fromCache = true
                return
            }
            do {
                image = try await ImageHandler.shared.image(for: url)
                fromCache = false
            } catch {
                failed = true
            }
        }
    }
}

#Preview {
    if let url = URL(string: "https://avatars.githubusercontent.com/u/82891068?v=4") {
        AsyncImageView(url: url)
            .frame(width: 200, height: 200)
    }
}
