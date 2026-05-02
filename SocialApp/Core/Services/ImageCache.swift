import UIKit

final class ImageCache: @unchecked Sendable {
    static let shared = ImageCache()

    static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(
            memoryCapacity: 20_000_000,
            diskCapacity: 100_000_000
        )
        return URLSession(configuration: config)
    }()

    private nonisolated(unsafe) let cache = NSCache<NSURL, CacheEntry>()
    private let ttl: TimeInterval = 5 * 60

    private init() {
        cache.countLimit = 150
        cache.totalCostLimit = 50_000_000

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleMemoryWarning),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }

    @objc private func handleMemoryWarning() {
        cache.removeAllObjects()
    }

    subscript(url: URL) -> UIImage? {
        get {
            guard let entry = cache.object(forKey: url as NSURL),
                  Date.now.timeIntervalSince(entry.timestamp) < ttl else {
                cache.removeObject(forKey: url as NSURL)
                return nil
            }
            return entry.image
        }
        set {
            if let image = newValue {
                let cost = Int(image.size.width * image.size.height * image.scale * image.scale * 4)
                cache.setObject(CacheEntry(image: image), forKey: url as NSURL, cost: cost)
            } else {
                cache.removeObject(forKey: url as NSURL)
            }
        }
    }
}

private final class CacheEntry {
    let image: UIImage
    let timestamp = Date.now

    init(image: UIImage) {
        self.image = image
    }
}
