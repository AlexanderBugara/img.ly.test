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

struct ContentView: View {
    @State private var image: UIImage? = nil
    @State private var editimage: UIImage? = nil
    @StateObject private var viewModel: ConentViewModel
    
    
    let photoEditorView: (PhotoEditorItem?, _ dissmiss: @escaping (Result<UIImage?, ImageEditorError>) -> Void) -> IamageEditorContainerView
    let editView: ([StateWithImage]) -> EditCachedImagesView
    
    init(imagesWithStagesLoader: ImagesWithStatesLoading,
        image: UIImage? = nil,
        editimage: UIImage? = nil,
        photoEditorView: @escaping (PhotoEditorItem?, _: @escaping (Result<UIImage?, ImageEditorError>) -> Void) -> IamageEditorContainerView,
         editView: @escaping ([StateWithImage]) -> EditCachedImagesView) {
        self.image = image
        self.editimage = editimage
        self._viewModel = StateObject(
            wrappedValue: ConentViewModel(
                showPhotoEditor: false,
                imagesWithStagesLoader: imagesWithStagesLoader))
        
        self.photoEditorView = photoEditorView
        self.editView = editView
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
            editView(viewModel.images ?? [])
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}
