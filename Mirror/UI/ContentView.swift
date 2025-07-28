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
    @Published var showPhotoEditor: Bool = false
    @Published var showImagePicker = false
    let imageWithStageLoader: ImageWithStageLoading
    private(set) var editorItem: PhotoEditorItem?
    
    init(showPhotoEditor: Bool, showImagePicker: Bool = false, imageWithStageLoader: ImageWithStageLoading) {
        self.showPhotoEditor = showPhotoEditor
        self.showImagePicker = showImagePicker
        self.imageWithStageLoader = imageWithStageLoader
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
        imageWithStageLoader.loadLatest { [unowned self] result in
            switch result {
            case let .success(restoreItem):
                self.presentPhotoEditor(.restore(restoreItem))
            case .failure: break
            }
        }
    }
}

struct ContentView: View {
    @State private var image: UIImage? = nil
    @State private var editimage: UIImage? = nil
    @StateObject private var viewModel: ConentViewModel
    
    let photoEditorView: (PhotoEditorItem?, _ dissmiss: @escaping (Result<UIImage?, PhotoEditorError>) -> Void) -> PhotoEditorContainerView
    
    init(imageWithStageLoader: ImageWithStageLoading, image: UIImage? = nil, editimage: UIImage? = nil, photoEditorView: @escaping (PhotoEditorItem?, _: @escaping (Result<UIImage?, PhotoEditorError>) -> Void) -> PhotoEditorContainerView) {
        self.image = image
        self.editimage = editimage
        self._viewModel = StateObject(wrappedValue: ConentViewModel(showPhotoEditor: false, imageWithStageLoader: imageWithStageLoader))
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
        .onAppear {
            viewModel.onAppear()
        }
    }
}
