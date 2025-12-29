//
//  DishFormViewModel.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DishFormViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var restaurant: String = ""
    @Published var selectedCategory: DishCategory = .platoPrincipal // Default to main course
    @Published var rating: Int = 3
    @Published var notes: String = ""
    @Published var favoriteIngredients: [String] = []
    @Published var newIngredient: String = ""
    @Published var imageData: Data?
    @Published var showImagePicker = false
    
    private let storageService: DishStorageServiceProtocol
    private let authService: AuthServiceProtocol
    private var editingDish: Dish?
    
    init(storageService: DishStorageServiceProtocol? = nil,
         authService: AuthServiceProtocol? = nil,
         dish: Dish? = nil) {
        if let service = storageService {
            self.storageService = service
        } else {
            self.storageService = DishStorageService()
        }
        
        if let service = authService {
            self.authService = service
        } else {
            // Access shared instance safely from MainActor context
            self.authService = AuthService.shared
        }
        
        self.editingDish = dish
        
        // Initialize properties from dish if provided
        if let dish = dish {
            self.name = dish.name
            self.restaurant = dish.restaurant
            self.selectedCategory = dish.category
            self.rating = dish.rating
            self.notes = dish.notes
            self.favoriteIngredients = dish.favoriteIngredients
            self.imageData = dish.imageData
        }
    }
    
    private func loadDish(_ dish: Dish) {
        name = dish.name
        restaurant = dish.restaurant
        selectedCategory = dish.category
        rating = dish.rating
        notes = dish.notes
        favoriteIngredients = dish.favoriteIngredients
        imageData = dish.imageData
    }
    
    func addIngredient() {
        let trimmed = newIngredient.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty && !favoriteIngredients.contains(trimmed) {
            favoriteIngredients.append(trimmed)
            newIngredient = ""
        }
    }
    
    func removeIngredient(_ ingredient: String) {
        favoriteIngredients.removeAll { $0 == ingredient }
    }
    
    func saveDish() async throws {
        print("🔐 Checking authentication...")
        guard let userId = authService.currentUser?.id else {
            print("❌ User not authenticated")
            throw NSError(domain: "AuthError", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated. Please sign in first."])
        }
        
        print("✅ User authenticated: \(userId)")
        
        let dish: Dish
        
        if let editing = editingDish {
            print("📝 Editing existing dish: \(editing.id)")
            dish = Dish(
                id: editing.id,
                name: name,
                restaurant: restaurant,
                category: selectedCategory,
                rating: rating,
                notes: notes,
                favoriteIngredients: favoriteIngredients,
                dateAdded: editing.dateAdded,
                imageData: imageData
            )
            print("💾 Updating dish in storage...")
            try await storageService.updateDish(dish, userId: userId)
            print("✅ Dish updated successfully")
        } else {
            print("➕ Creating new dish...")
            dish = Dish(
                name: name,
                restaurant: restaurant,
                category: selectedCategory,
                rating: rating,
                notes: notes,
                favoriteIngredients: favoriteIngredients,
                imageData: imageData
            )
            print("💾 Saving dish to storage...")
            print("📦 Dish ID: \(dish.id)")
            try await storageService.saveDish(dish, userId: userId)
            print("✅ Dish saved successfully")
        }
    }
    
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !restaurant.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var isEditing: Bool {
        editingDish != nil
    }
}

