//
//  ImageToLocalGalerySaver.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation
import Photos
#if targetEnvironment(simulator)
struct ImageToLocalGalerySaver: ImageSaving {
    func save(data: Data, completion: @escaping (Result<Void, ImageSavingError>) -> Void) {
        completion(.success(()))
    }
}
#else
struct ImageToLocalGalerySaver: ImageSaving {
    func save(data: Data, completion: @escaping (Result<Void, ImageSavingError>) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                completion(.failure(.writingPermissionError))
                return
            }
            
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: data, options: nil)
            }) { success, error in
                if success {
                    completion(.success(()))
                } else {
                    completion(.failure(.savingFaild))
                }
            }
        }
    }
}
#endif
