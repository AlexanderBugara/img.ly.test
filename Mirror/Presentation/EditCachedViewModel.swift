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
    private let onEdit: (StateWithImage) -> Void
    private let close: () -> Void
    private let imageRemover: ImageStateRemoving
    
    init(userChoice: String? = nil,
         showEditedCache: Bool = false,
         imageRemover: ImageStateRemoving,
         images: [StateWithImage] = [],
         onEdit: @escaping (StateWithImage) -> Void,
         close: @escaping () -> Void) {
        self.userChoice = userChoice
        self.images = images
        self.onEdit = onEdit
        self.imageRemover = imageRemover
        self.close = close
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
        imageRemover.remove(state: images[at].state) { [weak self] result in
            switch result {
            case .success:
                self?.images.remove(at: at)
                if self?.images.isEmpty ?? true{
                    self?.close()
                }
            case let .failure(error):
                break
            }
        }
    }
}
