//
//  ImageEditStateSaving.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct LocalImageJSON {
    let JSON: String
    let id: UUID
}

protocol StorageImageChangingStateSaving {
    func save(localImage: LocalImageJSON)
}

extension Storage: StorageImageChangingStateSaving {
    func save(localImage: LocalImageJSON) {
        
    }
}
