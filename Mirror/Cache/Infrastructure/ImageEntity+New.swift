//
//  ImageEntity.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation
import CoreData

extension ImageEntity {
    static func find(by id: String, in context: NSManagedObjectContext) throws -> ImageEntity? {
        let request = NSFetchRequest<ImageEntity>(entityName: entity().name!)
        request.predicate =  NSPredicate(format: "resourseID == %@", id)
        request.returnsObjectsAsFaults = false
        return try context.fetch(request).first
    }

    static func newUniqueInstance(by id: String, in context: NSManagedObjectContext) throws -> ImageEntity {
        try find(by: id, in: context).map(context.delete)
        return ImageEntity(context: context)
    }
    
    static func findLatest(in context: NSManagedObjectContext) throws -> ImageEntity? {
        let request = NSFetchRequest<ImageEntity>(entityName: entity().name!)
            request.sortDescriptors = [
                NSSortDescriptor(key: "timestamp", ascending: false)
            ]
            request.fetchLimit = 1
            request.returnsObjectsAsFaults = false

            return try context.fetch(request).first
    }
    
    static func all(in context: NSManagedObjectContext) throws -> [ImageEntity] {
        let request = NSFetchRequest<ImageEntity>(entityName: entity().name!)
            request.sortDescriptors = [
                NSSortDescriptor(key: "timestamp", ascending: false)
            ]
            request.returnsObjectsAsFaults = false
            return try context.fetch(request)
    }
}
