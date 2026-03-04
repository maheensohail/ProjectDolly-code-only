import Photos
import SwiftUI

/// Bridges `PHPhotoLibraryChangeObserver` (requires NSObject) without
/// forcing `PhotoLibraryService` itself to inherit from NSObject, which
/// breaks `@Observable` property tracking in SwiftUI.
private class PhotoLibraryChangeCoordinator: NSObject, PHPhotoLibraryChangeObserver {
    var onChange: (() -> Void)?

    func photoLibraryDidChange(_ changeInstance: PHChange) {
        DispatchQueue.main.async { [weak self] in
            self?.onChange?()
        }
    }
}

@Observable
class PhotoLibraryService {
    var recentPhotos: [UIImage] = []
    var authorizationStatus: PHAuthorizationStatus = .notDetermined
    var isLoading = false

    /// Tracks which photo indices are screenshots (by PHAsset mediaSubtypes).
    private(set) var screenshotIndices: Set<Int> = []

    private var fetchLimit: Int = 60
    private var changeCoordinator: PhotoLibraryChangeCoordinator?

    func requestAccessAndFetch(limit: Int = 60) {
        fetchLimit = limit
        isLoading = true
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
            DispatchQueue.main.async {
                self.authorizationStatus = status
                if status == .authorized || status == .limited {
                    self.startObservingIfNeeded()
                    self.fetchRecentPhotos(limit: limit)
                } else {
                    self.isLoading = false
                }
            }
        }
    }

    private func startObservingIfNeeded() {
        guard changeCoordinator == nil else { return }
        let coordinator = PhotoLibraryChangeCoordinator()
        coordinator.onChange = { [weak self] in
            guard let self else { return }
            self.fetchRecentPhotos(limit: self.fetchLimit)
        }
        PHPhotoLibrary.shared().register(coordinator)
        changeCoordinator = coordinator
    }

    deinit {
        if let coordinator = changeCoordinator {
            PHPhotoLibrary.shared().unregisterChangeObserver(coordinator)
        }
    }

    private func fetchRecentPhotos(limit: Int) {
        DispatchQueue.global(qos: .userInitiated).async {
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.fetchLimit = limit
            fetchOptions.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)

            let assets = PHAsset.fetchAssets(with: fetchOptions)
            let manager = PHImageManager.default()
            let targetSize = CGSize(width: 400, height: 400)
            let options = PHImageRequestOptions()
            options.isSynchronous = true
            options.deliveryMode = .fastFormat
            options.resizeMode = .fast
            // Use local thumbnails only -- avoids blocking on iCloud downloads
            // which causes photos to silently drop when the download fails.
            // iOS always keeps local thumbnail caches, which are fine for the grid.
            options.isNetworkAccessAllowed = false

            var loaded: [(Int, UIImage)] = []
            var ssIndices: Set<Int> = []

            for i in 0..<assets.count {
                let asset = assets.object(at: i)

                if asset.mediaSubtypes.contains(.photoScreenshot) {
                    ssIndices.insert(i)
                }

                manager.requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFill, options: options) { image, _ in
                    if let image {
                        loaded.append((i, image))
                    }
                }
            }

            // Sort by original index to preserve recency order in case of
            // any out-of-order completions, then extract images.
            loaded.sort { $0.0 < $1.0 }
            let images = loaded.map(\.1)

            DispatchQueue.main.async {
                self.recentPhotos = images
                self.screenshotIndices = ssIndices
                self.isLoading = false
            }
        }
    }

    /// Check if a photo at a given index is a screenshot via PHAsset metadata.
    func isScreenshot(at index: Int) -> Bool {
        screenshotIndices.contains(index)
    }

    /// Queries PHAsset directly for a given index to check screenshot subtype.
    /// Use this when the batch fetch result may not cover the index.
    func checkIsScreenshot(at index: Int, completion: @escaping @Sendable (Bool) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.fetchLimit = index + 1
            fetchOptions.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)

            let assets = PHAsset.fetchAssets(with: fetchOptions)
            guard index < assets.count else {
                DispatchQueue.main.async { completion(false) }
                return
            }

            let asset = assets.object(at: index)
            let result = asset.mediaSubtypes.contains(.photoScreenshot)

            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    func fetchFullResolution(at index: Int, completion: @escaping @Sendable (UIImage?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            fetchOptions.fetchLimit = index + 1
            fetchOptions.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)

            let assets = PHAsset.fetchAssets(with: fetchOptions)
            guard index < assets.count else {
                DispatchQueue.main.async { completion(nil) }
                return
            }

            let asset = assets.object(at: index)
            let manager = PHImageManager.default()
            let options = PHImageRequestOptions()
            options.isSynchronous = true
            options.deliveryMode = .highQualityFormat
            options.isNetworkAccessAllowed = true

            let screenScale = UIScreen.main.scale
            let screenSize = UIScreen.main.bounds.size
            let targetSize = CGSize(width: screenSize.width * screenScale, height: screenSize.height * screenScale)

            manager.requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFill, options: options) { image, _ in
                DispatchQueue.main.async {
                    completion(image)
                }
            }
        }
    }

    /// Heuristic: detect if a UIImage looks like a screenshot based on dimensions.
    /// Screenshots match the device screen's exact pixel dimensions.
    static func looksLikeScreenshot(_ image: UIImage) -> Bool {
        let w = image.size.width * image.scale
        let h = image.size.height * image.scale

        let knownScreens: [(CGFloat, CGFloat)] = [
            // iPhone 16 Pro Max / 15 Pro Max / 14 Pro Max
            (1320, 2868), (1290, 2796),
            // iPhone 16 Pro / 15 Pro / 14 Pro
            (1206, 2622), (1179, 2556),
            // iPhone 16 / 15 / 14 / 13 / 12
            (1170, 2532),
            // iPhone 16 Plus / 15 Plus / 14 Plus
            (1284, 2778),
            // iPhone SE (3rd gen)
            (750, 1334),
            // iPhone 11 / XR
            (828, 1792),
            // iPhone 11 Pro Max / XS Max
            (1242, 2688),
            // iPad Pro 12.9" / 11"
            (2048, 2732), (1668, 2388),
        ]

        for (sw, sh) in knownScreens {
            if (w == sw && h == sh) || (w == sh && h == sw) {
                return true
            }
        }

        return false
    }
}
