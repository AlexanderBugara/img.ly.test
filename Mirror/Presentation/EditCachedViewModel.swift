//
//  EditCachedViewModel.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import SwiftUI

final class EditCachedViewModel: ObservableObject {
    @Published private var userChoice: String?
    @Published var images: [StateWithImage]
    let onEdit: (StateWithImage) -> Void
    init(userChoice: String? = nil,
         showEditedCache: Bool = false,
         images: [StateWithImage] = [],
         onEdit: @escaping (StateWithImage) -> Void) {
        self.userChoice = userChoice
        self.images = images
        self.onEdit = onEdit
    }
    
    func set(_ images: [StateWithImage]) {
        self.images.append(contentsOf: images)
    }
    
    func editImage(at: Int) {
        guard at < images.count else {
            return
        }
        onEdit(images[at])
    }
    
    func removeImage(at: Int) {
        guard at < images.count else {
            return
        }
        
        images.remove(at: at)
    }
}
