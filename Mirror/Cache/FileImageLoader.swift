//
//  LocalImageLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation

struct FileImageLoader: ImageCache {
    
    func save(image: MirrorImage,
              completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        guard let fileName = image.fileName, let type = image.fileType else { return }
        let temporaryDirectoryURL = FileManager.default.temporaryDirectory
        let localURL = temporaryDirectoryURL.appendingPathComponent(UUID().uuidString, conformingTo: type)
        if FileManager.default.fileExists(atPath: localURL.path) {
          try? FileManager.default.removeItem(at: localURL)
        }

        try? image.image.write(to: localURL)
    }
}

