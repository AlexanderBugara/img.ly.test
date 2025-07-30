//
//  LocalImageLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation
import UniformTypeIdentifiers

protocol FileImageCach {
    func save(
        image: MirrorImage,
        completion: @escaping (Result<Void, ImageSavingError>) -> Void)
}

struct FileImageLoader: FileImageCach {
    
    func save(image: MirrorImage,
              completion: @escaping (Result<Void, ImageSavingError>) -> Void) {
        guard let fileName = image.fileName else {
            completion(.failure(.savingImageFailed))
            return
        }
        guard
            let sourceLocalURL = sourceLocalPath(id: fileName),
            let modifiedLocalURL = modifiedLocalPath(id: fileName) else {
            completion(.failure(.savingImageFailed))
            return
        }
        
        removeIfExist(url: sourceLocalURL)
        removeIfExist(url: modifiedLocalURL)

        try? image.image.write(to: modifiedLocalURL)
        try? image.source?.write(to: sourceLocalURL)
        completion(.success(()))
    }
}

extension FileImageLoader: ImageLoading {
    func load(state: MirrorEditState, completion: @escaping (Result<MirrorImage, ImageStateLoadingError>) -> Void) {
        guard
            let sourceLocalURL = sourceLocalPath(id: state.id),
            let modifiedLocalURL = modifiedLocalPath(id: state.id) else {
            completion(.failure(.loadingError))
            return
        }
        
        if let source = try? Data(contentsOf: sourceLocalURL),
        let modified = try? Data(contentsOf: modifiedLocalURL) {
            completion(.success(
                MirrorImage(
                    fileType: UTType.jpeg,
                    fileName: state.id,
                    image: modified,
                    serialized: nil,
                    source: source)))
        } else {
            completion(.failure(.loadingError))
        }
    }
}
extension FileImageLoader {
    func modifiedLocalPath(id: String) -> URL? {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let sanitized = id.replacingOccurrences(of: "/", with: "_")
        let modified = sanitized + "modify"

        let localModifyURL = documentsDirectory.appendingPathComponent(modified, conformingTo: UTType.jpeg)
        return localModifyURL
    }
    
    func sourceLocalPath(id: String) -> URL? {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let sanitized = id.replacingOccurrences(of: "/", with: "_")
        let localModifyURL = documentsDirectory.appendingPathComponent(sanitized, conformingTo: UTType.jpeg)
        return localModifyURL
    }
}

enum ImageFileRemovingError: Error {
    case removeFileError
}
protocol ImageFileRemoving {
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageFileRemovingError>) -> Void)
}

extension FileImageLoader: ImageFileRemoving {
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageFileRemovingError>) -> Void) {
        guard
            let sourceLocalURL = sourceLocalPath(id: state.id),
            let modifiedLocalURL = modifiedLocalPath(id: state.id) else {
            completion(.failure(.removeFileError))
            return
        }
        
        removeIfExist(url: sourceLocalURL)
        removeIfExist(url: modifiedLocalURL)
        completion(.success(()))
    }
    
    private func removeIfExist(url: URL) {
        if FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
