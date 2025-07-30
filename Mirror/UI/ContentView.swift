//
//  ContentView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI

enum PhotoEditorItem {
    case image(UIImage?)
    case restore(StateWithImage)
}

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

final class AlertCachedViewModel: ObservableObject {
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

struct ContentView: View {
    @State private var image: UIImage? = nil
    @State private var editimage: UIImage? = nil
    @StateObject private var viewModel: ConentViewModel
    
    
    let photoEditorView: (PhotoEditorItem?, _ dissmiss: @escaping (Result<UIImage?, PhotoEditorError>) -> Void) -> PhotoEditorContainerView
    
    init(imagesWithStagesLoader: ImagesWithStatesLoading, image: UIImage? = nil, editimage: UIImage? = nil, photoEditorView: @escaping (PhotoEditorItem?, _: @escaping (Result<UIImage?, PhotoEditorError>) -> Void) -> PhotoEditorContainerView) {
        self.image = image
        self.editimage = editimage
        self._viewModel = StateObject(wrappedValue: ConentViewModel(showPhotoEditor: false, imagesWithStagesLoader: imagesWithStagesLoader))
        
        self.photoEditorView = photoEditorView
    }
    
    var body: some View {
        VStack(spacing: 20) {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 300)
                    .cornerRadius(10)
            } else {
                Text("No image selected")
                    .foregroundColor(.gray)
            }
            
            Button("Pick Image") {
                viewModel.pickImage()
            }
            .padding()
        }
        .sheet(isPresented: $viewModel.showImagePicker) {
            ImagePicker(selectedImage: $image)
        }
        .sheet(isPresented: $viewModel.showPhotoEditor) {
            
            photoEditorView(viewModel.editorItem) { result in
                switch result {
                case let .success(img):
                    self.editimage = img
                    self.image = img
                case .failure:
                    break
                }
                viewModel.dismissPhotoEditor()
            }
        }
        .onChange(of: image) { newImage in
            if newImage != nil && newImage != editimage {
                viewModel.presentPhotoEditor(.image(newImage))
            }
        }
        .sheet(isPresented: $viewModel.showEditedCache) {
            AlertCachedView(images: viewModel.images ?? [])
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}
