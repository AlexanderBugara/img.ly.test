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
    
    init(userChoice: String? = nil,
         showEditedCache: Bool = false,
         images: [StateWithImage] = []) {
        self.userChoice = userChoice
        self.images = images
    }
    
    func set(_ images: [StateWithImage]) {
        self.images.append(contentsOf: images)
    }
    
    func editImage(at: Int) {
        
    }
    
    func removeImage(at: Int) {
        
    }
}
