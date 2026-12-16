//
//  ImageHandler.swift
//  NSCDemo
//
//  Created by Natalia Dal Pizzol on 16/12/26.
//

import UIKit
import Observation

/// Errors that ``ImageHandler`` can throw while loading a remote image.
enum ImageHandlerError: Error {
    /// The downloaded data couldn't be decoded into a `UIImage`.
    case invalidImageData
}

/// Downloads remote images and caches them in memory with `NSCache`.
@Observable
final class ImageHandler: NSObject, NSCacheDelegate, @unchecked Sendable {
    static let shared = ImageHandler()

    /// What happened to the cache, newest first. Always mutated on the main actor.
    private(set) var events: [String] = []

    /// Simulates a slow network by delaying every download (cache hits stay instant).
    var slowNetwork = false

    /// The in-memory cache of decoded images, keyed by each URL's string.
    @ObservationIgnored private let cache = NSCache<NSString, UIImage>()

    /// Maps each cached image back to its key, because the eviction delegate only receives the object.
    @ObservationIgnored private var keys: [ObjectIdentifier: String] = [:]
    @ObservationIgnored private let lock = NSLock()

    override init() {
        super.init()
        cache.name = "Remote Image Cache"
        cache.countLimit = 100
        cache.totalCostLimit = 50_000_000
        cache.delegate = self
    }

    /// The maximum number of images the cache should hold. `0` means no limit.
    var countLimit: Int {
        get { cache.countLimit }
        set { cache.countLimit = newValue }
    }

    /// The maximum total cost (decoded bytes) the cache should hold. `0` means no limit.
    var totalCostLimit: Int {
        get { cache.totalCostLimit }
        set { cache.totalCostLimit = newValue }
    }

    /// Returns the cached image for a URL, if there is one.
    func cachedImage(for url: URL) -> UIImage? {
        cache.object(forKey: url.absoluteString as NSString)
    }

    /// Returns the image at a URL, downloading and caching it if needed.
    ///
    /// - Parameter url: The URL of the image to load.
    /// - Returns: The decoded image.
    /// - Throws: ``ImageHandlerError/invalidImageData`` if the data isn't a
    ///   valid image, or any error `URLSession` throws during the download.
    func image(for url: URL) async throws -> UIImage {
        if let image = cachedImage(for: url) { return image }

        if slowNetwork { try await Task.sleep(for: .seconds(2)) }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let image = UIImage(data: data) else { throw ImageHandlerError.invalidImageData }

        lock.withLock { keys[ObjectIdentifier(image)] = url.absoluteString }
        cache.setObject(image, forKey: url.absoluteString as NSString, cost: Self.cost(of: image))
        log("⬇️ Downloaded \(Self.label(for: url.absoluteString))")
        return image
    }

    /// Removes the image for a URL from the cache.
    func removeImage(for url: URL) {
        cache.removeObject(forKey: url.absoluteString as NSString)
    }

    /// Removes every image from the cache.
    func removeAll() {
        cache.removeAllObjects()
        log("🗑️ Removed all objects")
    }

    /// The decoded bitmap size, used as the cache cost.
    static func cost(of image: UIImage) -> Int {
        image.cgImage.map { $0.bytesPerRow * $0.height } ?? 0
    }

    // Called for limit evictions and for explicit removals alike.
    func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any) {
        let key = lock.withLock { keys.removeValue(forKey: ObjectIdentifier(obj as AnyObject)) }
        if let key { log("♻️ Evicted \(Self.label(for: key))") }
    }

    /// Turns ".../official-artwork/25.png" into "#25".
    private static func label(for key: String) -> String {
        "#" + (URL(string: key)?.deletingPathExtension().lastPathComponent ?? key)
    }

    private func log(_ message: String) {
        Task { @MainActor in
            events.insert(message, at: 0)
            if events.count > 100 { events.removeLast() }
        }
    }
}
