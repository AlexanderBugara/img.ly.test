//
//  ImageSaving.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

enum ImageSavingError: Error {
    case writingPermissionError
    case savingFaild
}

protocol ImageSaving {
    func save(
        data: Data,
        completion: @escaping (Result<Void, ImageSavingError>) -> Void)
}


