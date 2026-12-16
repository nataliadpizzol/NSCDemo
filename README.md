# NSCDemo

A small SwiftUI app for showcasing how `NSCache` behaves. It loads Pokémon artwork from PokéAPI, caches it in memory, and lets you play with the cache to fill up, hit its limits and see it drop images in real time.

## Things to try

1. Scroll the Pokémon list, then open Playground to see the cached images.
2. Lower `countLimit` to 10 and watch older images get evicted.
3. In the Pokémon tab, turn on **Slow network**: downloads take 2 s, but cached images still appear instantly.
4. Tap **Remove all objects** and scroll again. Every image downloads again.

## How it works

- `ImageHandler`: a shared `NSCache<NSString, UIImage>`. The cost of each image is its decoded bitmap size (`bytesPerRow × height`), so `totalCostLimit` is roughly in bytes.
- `NSCacheDelegate.cache(_:willEvictObject:)` logs evictions. The delegate only receives the evicted object, so the handler keeps an `ObjectIdentifier → key` map to know which URL was removed.
- `AsyncImageView`: checks the cache first, then downloads. Loading is cancelled when a row scrolls off screen.

## NSCache vs. Dictionary

- Evicts objects automatically when memory is low or a limit is reached
- Thread-safe
- Doesn't copy its keys
- Limits are suggestions, not guarantees, so never treat it as storage

## Requirements

- Xcode with the iOS 27 SDK
- iOS 27+
- Network access (images come from PokéAPI)

## Run it

1. Clone the repo
2. Open `NSCDemo.xcodeproj`
3. Select a simulator and press ⌘R

## Further reading

- [`NSCache` documentation](https://developer.apple.com/documentation/foundation/nscache)
