//
//  DishListViewModel.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DishListViewModel: ObservableObject {
    @Published var dishes: [Dish] = []
    @Published var searchText = ""
    @Published var selectedCategory: DishCategory?
    @Published var isLoading = false
    
    private let storageService: DishStorageServiceProtocol
    private let authService: AuthServiceProtocol
    
    init(storageService: DishStorageServiceProtocol? = nil,
         authService: AuthServiceProtocol? = nil) {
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
    }
    
    func loadDishes() async {
        guard let userId = authService.currentUser?.id else { return }
        
        isLoading = true
        do {
            dishes = try await storageService.getAllDishes(userId: userId)
        } catch {
            print("Error loading dishes: \(error)")
        }
        isLoading = false
    }
    
    func deleteDish(_ dish: Dish) async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            try await storageService.deleteDish(dish, userId: userId)
            await loadDishes()
        } catch {
            print("Error deleting dish: \(error)")
        }
    }
    
    var filteredDishes: [Dish] {
        var filtered = dishes
        
        // Filter by category
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            let lowerQuery = searchText.lowercased()
            filtered = filtered.filter { dish in
                dish.name.lowercased().contains(lowerQuery) ||
                dish.restaurant.lowercased().contains(lowerQuery) ||
                dish.notes.lowercased().contains(lowerQuery) ||
                dish.favoriteIngredients.contains { $0.lowercased().contains(lowerQuery) }
            }
        }
        
        return filtered
    }
    
    var allRestaurants: [String] {
        Array(Set(dishes.map { $0.restaurant })).sorted()
    }
    
    var categoryCounts: [DishCategory: Int] {
        Dictionary(grouping: dishes, by: { $0.category })
            .mapValues { $0.count }
    }
}

