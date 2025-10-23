//
//  ImageCacheService.swift
//  QuantronTestProject
//
//  Created by Kiro on 24.10.2025.
//

import UIKit

protocol ImageCacheServiceProtocol {
    func image(forKey key: String) -> UIImage?
    func setImage(_ image: UIImage?, forKey key: String)
    func removeImage(forKey key: String)
    func clearCache()
}

final class ImageCacheService: ImageCacheServiceProtocol {

    private let memoryCache = NSCache<NSString, UIImage>()
    
    private let diskCacheURL: URL
    
    private let diskQueue = DispatchQueue(label: "com.app.imagecache.disk", qos: .utility)
    
    init() {
        memoryCache.countLimit = 50
        memoryCache.totalCostLimit = 50 * 1024 * 1024
        
        let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        diskCacheURL = cacheDirectory.appendingPathComponent("ImageCache", isDirectory: true)
        
        try? FileManager.default.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleMemoryWarning),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func image(forKey key: String) -> UIImage? {
        if let cachedImage = memoryCache.object(forKey: key as NSString) {
            return cachedImage
        }
        
        if let diskImage = loadImageFromDisk(key: key) {
            memoryCache.setObject(diskImage, forKey: key as NSString)
            return diskImage
        }
        
        return nil
    }
    
    func setImage(_ image: UIImage?, forKey key: String) {
        guard let image = image else {
            removeImage(forKey: key)
            return
        }
        
        memoryCache.setObject(image, forKey: key as NSString)
        
        diskQueue.async { [weak self] in
            self?.saveImageToDisk(image, key: key)
        }
    }
    
    func removeImage(forKey key: String) {
        memoryCache.removeObject(forKey: key as NSString)
        
        diskQueue.async { [weak self] in
            guard let self = self else { return }
            let fileURL = self.diskCacheURL.appendingPathComponent(key.md5Hash)
            try? FileManager.default.removeItem(at: fileURL)
        }
    }
    
    func clearCache() {
        memoryCache.removeAllObjects()
        
        diskQueue.async { [weak self] in
            guard let self = self else { return }
            try? FileManager.default.removeItem(at: self.diskCacheURL)
            try? FileManager.default.createDirectory(at: self.diskCacheURL, withIntermediateDirectories: true)
        }
    }
    
    private func loadImageFromDisk(key: String) -> UIImage? {
        let fileURL = diskCacheURL.appendingPathComponent(key.md5Hash)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }
    
    private func saveImageToDisk(_ image: UIImage, key: String) {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        let fileURL = diskCacheURL.appendingPathComponent(key.md5Hash)
        try? data.write(to: fileURL)
    }
    
    @objc private func handleMemoryWarning() {
        memoryCache.removeAllObjects()
    }
}

private extension String {
    var md5Hash: String {
        return String(self.hashValue)
    }
}
