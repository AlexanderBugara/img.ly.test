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
        guard let fileName = image.fileName, let type = image.fileType else {
            completion(.failure(.savingImageFailed))
            return
        }
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            completion(.failure(.savingImageFailed))
            return
        }
        let sanitized = fileName.replacingOccurrences(of: "/", with: "_")
        let localURL = documentsDirectory.appendingPathComponent(sanitized, conformingTo: type)
        if FileManager.default.fileExists(atPath: localURL.path) {
          try? FileManager.default.removeItem(at: localURL)
        }

        try? image.image.write(to: localURL)
        completion(.success(()))
    }
}

extension FileImageLoader: ImageLoading {
    func load(state: MirrorEditState, completion: @escaping (Result<MirrorImage, ImageStateLoadingError>) -> Void) {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            completion(.failure(.loadingError))
            return
        }
        let sanitized = state.id.replacingOccurrences(of: "/", with: "_")
        let localURL = documentsDirectory.appendingPathComponent(sanitized, conformingTo: UTType.jpeg)
        if let image = try? Data(contentsOf: localURL)  {
            completion(.success(MirrorImage(fileType: UTType.jpeg, fileName: state.id, image: image, serialized: nil)))
        } else {
            completion(.failure(.loadingError))
        }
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
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            completion(.failure(.removeFileError))
            return
        }
        let sanitized = state.id.replacingOccurrences(of: "/", with: "_")
        let localURL = documentsDirectory.appendingPathComponent(sanitized, conformingTo: UTType.jpeg)
        if FileManager.default.fileExists(atPath: localURL.path) {
            do {
                try FileManager.default.removeItem(at: localURL)
                completion(.success(()))
            } catch {
                completion(.failure(.removeFileError))
            }
        }
    }
}
