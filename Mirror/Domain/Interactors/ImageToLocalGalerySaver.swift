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
        completion(.success("any-id"))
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
                    data: image.data, 
                    options: nil)
            }, completionHandler: { success, error in
                DispatchQueue.main.async {
                    if let error = error {
                        completion(.failure(.savingFaild))
                    } else if let id = assetIdentifier {
                        completion(.success(id))
                    } else {
                        completion(.failure(.savingFaild))
                    }
                }
            })
        }
    }
}
#endif
