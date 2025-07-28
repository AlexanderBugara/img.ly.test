//
//  LocalImageLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation
import UniformTypeIdentifiers

struct FileImageLoader: ImageCache {
    
    func save(image: MirrorImage,
              completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        guard let fileName = image.fileName, let type = image.fileType else { return }
        let temporaryDirectoryURL = FileManager.default.temporaryDirectory
        let localURL = temporaryDirectoryURL.appendingPathComponent(fileName, conformingTo: type)
        if FileManager.default.fileExists(atPath: localURL.path) {
          try? FileManager.default.removeItem(at: localURL)
        }

        try? image.image.write(to: localURL)
    }
}

extension FileImageLoader: ImageLoading {
    func load(state: MirrorEditState, completion: @escaping (Result<MirrorImage, ImageStateLoadingError>) -> Void) {
        guard let type = UTType("jpeg") else {
            completion(.failure(.loadingError))
            return
        }
        
        let temporaryDirectoryURL = FileManager.default.temporaryDirectory
        let localURL = temporaryDirectoryURL.appendingPathComponent(state.id, conformingTo: type)
        if let image = try? Data(contentsOf: localURL)  {
            completion(.success(MirrorImage(fileType: type, fileName: state.id, image: image, serialized: nil)))
        } else {
            completion(.failure(.loadingError))
        }
    }
}
