//
//  LocalImageLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation

struct LocalImageLoader: ImageCache {
    
    func save(image: MirrorImage,
              completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        guard let fileName = image.fileName else { return }
        let temporaryDirectoryURL = FileManager.default.temporaryDirectory
        let localURL = temporaryDirectoryURL.appending(component: fileName)
        if FileManager.default.fileExists(atPath: localURL.path) {
          try? FileManager.default.removeItem(at: localURL)
        }

        try? image.image.write(to: localURL)
    }
}

