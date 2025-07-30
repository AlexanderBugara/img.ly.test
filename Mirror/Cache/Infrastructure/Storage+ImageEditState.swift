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

protocol StorageImageSateLoading {
    func latest(completion: @escaping (LocalImageState?) -> Void)
}

protocol StorageImageSatesLoading {
    func all(completion: @escaping ([LocalImageState]) -> Void)
}

protocol StorageImageSateDeletion {
    func remove(state: LocalImageState, completion: @escaping () -> Void)
}

extension Storage: StorageImageChangingStateSaving {
    func save(state: LocalImageState, completion: @escaping () -> Void) {
        perform { context in
            do {
                let imageEntity = try ImageEntity.newUniqueInstance(by: state.id, in: context)
                imageEntity.resourseID = state.id
                imageEntity.json = state.JSON
                imageEntity.timestamp = Date()
                try context.save()
                completion()
            } catch {
                completion()
            }
        }
    }
}
extension Storage: StorageImageSateLoading {
    func latest(completion: @escaping (LocalImageState?) -> Void) {
        perform { context in
            do {
                let imageEntity = try ImageEntity.findLatest(in: context)
                guard
                    let json = imageEntity?.json,
                    let id = imageEntity?.resourseID
                else {
                    completion(nil)
                    return
                }
                
                let state = LocalImageState(JSON: json, id: id)
                completion(state)
            } catch {
                completion(nil)
            }
        }
    }
}

extension Storage: StorageImageSateDeletion {
    func remove(state: LocalImageState, completion: @escaping () -> Void) {
        perform { context in
            do {
                try ImageEntity.find(by: state.id, in: context)
                    .map(context.delete)
                    .map(context.save)
                completion()
            } catch {
                completion()
            }
        }
    }
}

extension Storage: StorageImageSatesLoading {
    func all(completion: @escaping ([LocalImageState]) -> Void) {
        perform { context in
            do {
                let imageEntities = try ImageEntity.all(in: context)
                
                completion(imageEntities.compactMap {
                    guard
                        let json = $0.json,
                        let id = $0.resourseID
                    else {
                        return nil
                    }
                    return LocalImageState(JSON: json, id: id)
                })
            } catch {
                completion([])
            }
        }
    }
}
