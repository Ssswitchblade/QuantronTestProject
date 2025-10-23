//
//  ImageProcessingService.swift
//  QuantronTestProject
//
//  Created by Kiro on 24.10.2025.
//

import UIKit

protocol ImageProcessingServiceProtocol {
    func convertToBase64(_ image: UIImage, completion: @escaping (String?) -> Void)
    func convertFromBase64(_ base64String: String, completion: @escaping (UIImage?) -> Void)
    func resizeImage(_ image: UIImage, maxSize: CGFloat) -> UIImage
}

final class ImageProcessingService: ImageProcessingServiceProtocol {
    
    private let processingQueue = DispatchQueue(label: "com.app.imageprocessing", qos: .userInitiated)
    private let imageCache: ImageCacheServiceProtocol
    
    private let maxImageSize: CGFloat = 1024
    private let compressionQuality: CGFloat = 0.7
    
    
    init(imageCache: ImageCacheServiceProtocol) {
        self.imageCache = imageCache
    }
    
    func convertToBase64(_ image: UIImage, completion: @escaping (String?) -> Void) {
        processingQueue.async { [weak self] in
            guard let self = self else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            
            let resizedImage = self.resizeImage(image, maxSize: self.maxImageSize)
            
            guard let imageData = resizedImage.jpegData(compressionQuality: self.compressionQuality) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }

            let base64String = imageData.base64EncodedString()
            
            DispatchQueue.main.async {
                completion(base64String)
            }
        }
    }
    
    func convertFromBase64(_ base64String: String, completion: @escaping (UIImage?) -> Void) {
        if let cachedImage = imageCache.image(forKey: base64String) {
            completion(cachedImage)
            return
        }

        processingQueue.async { [weak self] in
            guard let imageData = Data(base64Encoded: base64String),
                  let image = UIImage(data: imageData) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self?.imageCache.setImage(image, forKey: base64String)
            
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }
    
    func resizeImage(_ image: UIImage, maxSize: CGFloat) -> UIImage {
        let size = image.size
        
        guard size.width > maxSize || size.height > maxSize else {
            return image
        }
        
        let aspectRatio = size.width / size.height
        let newSize: CGSize
        
        if size.width > size.height {
            newSize = CGSize(width: maxSize, height: maxSize / aspectRatio)
        } else {
            newSize = CGSize(width: maxSize * aspectRatio, height: maxSize)
        }
        
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resizedImage = renderer.image { context in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        
        return resizedImage
    }
}
