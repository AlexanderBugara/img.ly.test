//
//  ImageToLocalGalerySaver.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation
import Photos
#if targetEnvironment(simulator)
struct ImageToLocalGalerySaver: ImageCache {
    func save(image: MirrorImage, completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        completion(.success(UUID().uuidString))
    }
}
#else
struct ImageToLocalGalerySaver: ImageCache {
    func save(image: MirrorImage, completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                completion(.failure(.writingPermissionError))
                return
            }
            var assetIdentifier: String?
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetCreationRequest.forAsset()
                
                if let placeholder = request.placeholderForCreatedAsset {
                    assetIdentifier = placeholder.localIdentifier
                }
                request.addResource(
                    with: .photo,
                    data: image.image,
                    options: nil)
            }, completionHandler: { success, error in
                DispatchQueue.main.async {
                    if error != nil {
                        completion(.failure(.savingImageFailed))
                    } else if let id = assetIdentifier {
                        completion(.success(id))
                    } else {
                        completion(.failure(.savingImageFailed))
                    }
                }
            })
        }
    }
}
#endif
