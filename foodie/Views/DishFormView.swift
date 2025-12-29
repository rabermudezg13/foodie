//
//  DishFormView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct DishFormView: View {
    @StateObject private var formViewModel: DishFormViewModel
    @ObservedObject var viewModel: DishListViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showImagePicker = false
    @State private var showCamera = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    init(dish: Dish? = nil, viewModel: DishListViewModel) {
        _formViewModel = StateObject(wrappedValue: DishFormViewModel(dish: dish))
        self.viewModel = viewModel
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Image Section
                Section {
                    Button(action: {
                        showImagePicker = true
                    }) {
                        HStack {
                            if let imageData = formViewModel.imageData,
                               let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 200)
                                    .cornerRadius(12)
                                    .clipped()
                            } else {
                                VStack {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.blue)
                                    Text("form.add.photo".localized)
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 200)
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // Basic Info
                Section("form.basic.info".localized) {
                    TextField("form.dish.name".localized, text: $formViewModel.name)
                    TextField("form.restaurant".localized, text: $formViewModel.restaurant)
                    
                    Picker("form.category".localized, selection: $formViewModel.selectedCategory) {
                        ForEach(DishCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.localizedName)
                            }
                            .tag(category)
                        }
                    }
                }
                
                // Rating
                Section("form.rating".localized) {
                    HStack {
                        Text("form.rating".localized)
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(1...5, id: \.self) { rating in
                                Button(action: {
                                    formViewModel.rating = rating
                                }) {
                                    Image(systemName: rating <= formViewModel.rating ? "star.fill" : "star")
                                        .foregroundColor(rating <= formViewModel.rating ? .yellow : .gray)
                                }
                            }
                        }
                    }
                }
                
                // Favorite Ingredients
                Section("form.favorite.ingredients".localized) {
                    ForEach(formViewModel.favoriteIngredients, id: \.self) { ingredient in
                        HStack {
                            Text(ingredient)
                            Spacer()
                            Button(action: {
                                formViewModel.removeIngredient(ingredient)
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    
                    HStack {
                        TextField("form.add.ingredient".localized, text: $formViewModel.newIngredient)
                            .onSubmit {
                                formViewModel.addIngredient()
                            }
                        Button(action: {
                            formViewModel.addIngredient()
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                        .disabled(formViewModel.newIngredient.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                
                // Notes
                Section("form.notes".localized) {
                    TextEditor(text: $formViewModel.notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle(formViewModel.isEditing ? "form.edit.dish".localized : "form.new.dish".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("button.cancel".localized) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("button.save".localized) {
                        Task {
                            print("🔄 Starting save process...")
                            print("📝 Dish name: \(formViewModel.name)")
                            print("🏪 Restaurant: \(formViewModel.restaurant)")
                            
                            do {
                                try await formViewModel.saveDish()
                                print("✅ Dish saved successfully")
                                await viewModel.loadDishes()
                                print("✅ Dishes reloaded")
                                dismiss()
                            } catch {
                                print("❌ Error saving dish: \(error)")
                                print("❌ Error details: \(error.localizedDescription)")
                                errorMessage = error.localizedDescription
                                showError = true
                            }
                        }
                    }
                    .disabled(!formViewModel.isValid)
                    .alert("Error", isPresented: $showError) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text(errorMessage ?? "Unknown error occurred")
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(imageData: $formViewModel.imageData)
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var imageData: Data?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage,
               let imageData = editedImage.jpegData(compressionQuality: 0.8) {
                parent.imageData = imageData
            } else if let originalImage = info[.originalImage] as? UIImage,
                      let imageData = originalImage.jpegData(compressionQuality: 0.8) {
                parent.imageData = imageData
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    DishFormView(viewModel: DishListViewModel())
}

