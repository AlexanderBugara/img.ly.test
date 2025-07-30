//
//  ConentViewModel.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import Foundation

final class ConentViewModel: ObservableObject {
    @Published var showPhotoEditor: Bool
    @Published var showImagePicker: Bool
    @Published var showEditedCache: Bool
    private(set) var images: [StateWithImage]?
    
    private let imagesWithStagesLoader: ImagesWithStatesLoading
    private(set) var editorItem: PhotoEditorItem?
    
    init(
        showPhotoEditor: Bool,
        showImagePicker: Bool = false,
        showEditedCache: Bool = false,
        imagesWithStagesLoader: ImagesWithStatesLoading) {
        self.showPhotoEditor = showPhotoEditor
        self.showImagePicker = showImagePicker
        self.showEditedCache = showEditedCache
        self.imagesWithStagesLoader = imagesWithStagesLoader
    }
    
    func pickImage() {
        showImagePicker = true
    }
    
    func dismissPhotoEditor() {
        showPhotoEditor = false
    }
    
    func presentPhotoEditor(_ item: PhotoEditorItem) {
        editorItem = item
        showPhotoEditor = true
    }
    
    func onAppear() {
        imagesWithStagesLoader.loadAll { [unowned self] result in
            switch result {
            case let .success(restoreItems):
                guard !restoreItems.isEmpty else {
                    return
                }
                images = restoreItems
                showEditedCache = true
            case .failure: break
            }
        }
    }
}
