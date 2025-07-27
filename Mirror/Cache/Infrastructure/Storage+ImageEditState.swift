//
//  ImageEditStateSaving.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct LocalImageState {
    let JSON: String
    let id: String
}

protocol StorageImageChangingStateSaving {
    func save(state: LocalImageState, completion: @escaping () -> Void)
}

extension Storage: StorageImageChangingStateSaving {
    func save(state: LocalImageState, completion: @escaping () -> Void) {
        perform { context in
            _ = Result {
                let imageEntity = try ImageEntity.newUniqueInstance(by: state.id, in: context)
                imageEntity.resourseID = state.id
                imageEntity.json = state.JSON
                imageEntity.timestamp = Date()
                try context.save()
            }
            completion()
        }
    }
}
