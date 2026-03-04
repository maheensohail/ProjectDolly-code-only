//
//  BundleImage.swift
//  Project Dolly
//
//  Helper to load images from bundle Resources folder
//

import SwiftUI

// MARK: - Image Cache for Performance
class ImageCache {
    static let shared = ImageCache()
    private var cache = NSCache<NSString, UIImage>()
    
    init() {
        cache.countLimit = 100 // Limit to 100 images in memory
        cache.totalCostLimit = 50 * 1024 * 1024 // 50 MB limit
    }
    
    func get(_ key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func set(_ key: String, image: UIImage) {
        cache.setObject(image, forKey: key as NSString)
    }
}

/// Loads an image from the app bundle (not Assets.xcassets)
struct BundleImage: View {
    let name: String
    
    var body: some View {
        if let uiImage = loadImage() {
            Image(uiImage: uiImage)
                .resizable()
        } else {
            // Fallback if image not found
            Rectangle()
                .fill(Color.gray.opacity(0.3))
        }
    }
    
    /// Load a bundle image by name as a UIImage (static utility for use outside of SwiftUI views)
    static func loadUIImage(named name: String) -> UIImage? {
        return BundleImage(name: name).loadImage()
    }

    func loadImage() -> UIImage? {
        // Check cache first
        if let cached = ImageCache.shared.get(name) {
            return cached
        }
        
        // Load from disk and cache
        // Determine file extension and base name
        var ext = "png"
        var baseName = name
        
        // Handle .webp extensions (like .jpg.webp)
        if name.hasSuffix(".jpg.webp") {
            ext = "jpg.webp"
            baseName = name.replacingOccurrences(of: ".jpg.webp", with: "")
        } else if name.hasSuffix(".webp") {
            ext = "webp"
            baseName = name.replacingOccurrences(of: ".webp", with: "")
        } else if name.hasSuffix(".jpg") || name.hasSuffix(".jpeg") {
            ext = name.hasSuffix(".jpg") ? "jpg" : "jpeg"
            baseName = name.replacingOccurrences(of: ".\(ext)", with: "")
        } else if name.hasSuffix(".png") {
            ext = "png"
            baseName = name.replacingOccurrences(of: ".png", with: "")
        } else if name.hasSuffix(".svg") {
            ext = "svg"
            baseName = name.replacingOccurrences(of: ".svg", with: "")
        } else {
            // No extension provided, remove it from baseName
            baseName = name
        }
        
        let scale = Int(UIScreen.main.scale)
        
        // Try scaled version first (@2x, @3x) - only for standard formats
        if scale > 1 && !ext.contains("webp") && ext != "svg" {
            let scaledName = "\(baseName)@\(scale)x"
            if let path = Bundle.main.path(forResource: scaledName, ofType: ext) {
                if let image = UIImage(contentsOfFile: path) {
                    ImageCache.shared.set(name, image: image) // Cache it
                    return image
                }
            }
        }
        
        // Try direct file path (for files with subdirectories like "Ads/nike-account.jpg")
        if let url = Bundle.main.url(forResource: baseName, withExtension: ext) {
            if let image = UIImage(contentsOfFile: url.path) {
                ImageCache.shared.set(name, image: image) // Cache it
                return image
            }
        }
        
        // Fallback: try without extension (file might include full name)
        if let url = Bundle.main.url(forResource: name, withExtension: nil) {
            if let image = UIImage(contentsOfFile: url.path) {
                ImageCache.shared.set(name, image: image) // Cache it
                return image
            }
        }
        
        // Last resort: try path method
        if let path = Bundle.main.path(forResource: baseName, ofType: ext) {
            if let image = UIImage(contentsOfFile: path) {
                ImageCache.shared.set(name, image: image) // Cache it
                return image
            }
        }
        
        // Image not found - fail silently for performance
        return nil
    }
}

