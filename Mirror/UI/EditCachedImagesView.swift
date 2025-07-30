//
//  EditCachedImagesView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import SwiftUI

struct EditCachedImagesView: View {
    @StateObject var viewModel: EditCachedViewModel
    @State private var selectedIndex: Int? = nil
    
    init(images: [StateWithImage], 
         imageRemover: ImageStateRemoving,
         onEdit: @escaping (StateWithImage) -> Void,
         close: @escaping () -> Void) {
        self._viewModel = StateObject(wrappedValue: EditCachedViewModel(
            imageRemover: imageRemover,
            images: images,
            onEdit: onEdit, 
            close: close))
    }
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.images.indices, id: \.self) { index in
                    Image(uiImage: UIImage(data: viewModel.images[index].image.image) ?? UIImage())
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 100, height: 100)
                        .clipped()
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(selectedIndex == index ? Color.blue : Color.clear, lineWidth: 3)
                        )
                        .onTapGesture {
                            selectedIndex = selectedIndex == index ? nil : index
                        }
                }
            }
            .padding()
            if let index = selectedIndex {
                HStack {
                    Button(action: {
                        viewModel.removeImage(at: index)
                        selectedIndex = nil // Deselect after removing
                    }) {
                        Label("Remove", systemImage: "trash")
                    }
                    .foregroundColor(.red)

                    Spacer()

                    Button(action: {
                        viewModel.editImage(at: index)
                    }) {
                        Label("Edit", systemImage: "pencil")
                    }
                }
                .padding()
                .background(Color(UIColor.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                .transition(.move(edge: .bottom))
            }
        }
    }
}
