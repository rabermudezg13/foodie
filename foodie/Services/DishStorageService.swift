//
//  DishStorageService.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation

protocol DishStorageServiceProtocol {
    func saveDish(_ dish: Dish, userId: String) async throws
    func getAllDishes(userId: String) async throws -> [Dish]
    func deleteDish(_ dish: Dish, userId: String) async throws
    func updateDish(_ dish: Dish, userId: String) async throws
    func searchDishes(query: String, userId: String) async throws -> [Dish]
    func getDishesByCategory(_ category: DishCategory, userId: String) async throws -> [Dish]
    func getDishesByRestaurant(_ restaurant: String, userId: String) async throws -> [Dish]
}

class DishStorageService: DishStorageServiceProtocol {
    private let cloudKitService = CloudKitService.shared
    private let dishesKeyPrefix = "saved_dishes_" // Prefix for user-specific keys
    
    private func dishesKey(for userId: String) -> String {
        return "\(dishesKeyPrefix)\(userId)"
    }
    
    func saveDish(_ dish: Dish, userId: String) async throws {
        print("💾 DishStorageService.saveDish called")
        print("📦 Dish ID: \(dish.id)")
        print("👤 User ID: \(userId)")
        
        // Try to save to CloudKit first
        do {
            print("☁️ Attempting to save to CloudKit...")
            try await cloudKitService.saveDish(dish, userId: userId)
            print("✅ CloudKit save successful")
        } catch {
            // If CloudKit fails, log but continue to save locally
            print("⚠️ CloudKit save failed, saving locally: \(error)")
        }
        
        // Always save locally as backup
        print("💿 Saving to local storage...")
        var dishes = await getAllDishesLocal(userId: userId)
        print("📊 Current local dishes count: \(dishes.count)")
        dishes.removeAll { $0.id == dish.id }
        dishes.append(dish)
        print("📊 New local dishes count: \(dishes.count)")
        try saveDishesLocal(dishes, userId: userId)
        print("✅ Local save successful")
    }
    
    func getAllDishes(userId: String) async throws -> [Dish] {
        // Try CloudKit first
        do {
            let dishes = try await cloudKitService.fetchDishes(userId: userId)
            // Update local cache
            try saveDishesLocal(dishes, userId: userId)
            return dishes
        } catch {
            // Fallback to local storage
            print("CloudKit error, using local storage: \(error)")
            return await getAllDishesLocal(userId: userId)
        }
    }
    
    func deleteDish(_ dish: Dish, userId: String) async throws {
        // Try to delete from CloudKit first
        do {
            try await cloudKitService.deleteDish(dish.id.uuidString)
        } catch {
            // If CloudKit fails, log but continue to delete locally
            print("CloudKit delete failed, deleting locally: \(error)")
        }
        
        // Always delete locally
        var dishes = await getAllDishesLocal(userId: userId)
        dishes.removeAll { $0.id == dish.id }
        try saveDishesLocal(dishes, userId: userId)
    }
    
    func updateDish(_ dish: Dish, userId: String) async throws {
        // Try to update in CloudKit first
        do {
            try await cloudKitService.saveDish(dish, userId: userId)
        } catch {
            // If CloudKit fails, log but continue to update locally
            print("CloudKit update failed, updating locally: \(error)")
        }
        
        // Always update locally
        var dishes = await getAllDishesLocal(userId: userId)
        if let index = dishes.firstIndex(where: { $0.id == dish.id }) {
            dishes[index] = dish
        } else {
            dishes.append(dish)
        }
        try saveDishesLocal(dishes, userId: userId)
    }
    
    func searchDishes(query: String, userId: String) async throws -> [Dish] {
        let dishes = try await getAllDishes(userId: userId)
        let lowerQuery = query.lowercased()
        return dishes.filter { dish in
            dish.name.lowercased().contains(lowerQuery) ||
            dish.restaurant.lowercased().contains(lowerQuery) ||
            dish.notes.lowercased().contains(lowerQuery) ||
            dish.favoriteIngredients.contains { $0.lowercased().contains(lowerQuery) }
        }
    }
    
    func getDishesByCategory(_ category: DishCategory, userId: String) async throws -> [Dish] {
        let dishes = try await getAllDishes(userId: userId)
        return dishes.filter { $0.category == category }
    }
    
    func getDishesByRestaurant(_ restaurant: String, userId: String) async throws -> [Dish] {
        let dishes = try await getAllDishes(userId: userId)
        return dishes.filter { $0.restaurant.lowercased() == restaurant.lowercased() }
    }
    
    // MARK: - Local Storage (Fallback)
    
    private func getAllDishesLocal(userId: String) async -> [Dish] {
        let key = dishesKey(for: userId)
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return []
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        guard let dishes = try? decoder.decode([Dish].self, from: data) else {
            return []
        }
        return dishes.sorted { $0.dateAdded > $1.dateAdded }
    }
    
    private func saveDishesLocal(_ dishes: [Dish], userId: String) throws {
        let key = dishesKey(for: userId)
        print("💿 Encoding dishes for local storage...")
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(dishes)
        print("💿 Data size: \(data.count) bytes")
        UserDefaults.standard.set(data, forKey: key)
        print("✅ Data saved to UserDefaults with key: \(key)")
        
        // Verify it was saved
        if let savedData = UserDefaults.standard.data(forKey: key) {
            print("✅ Verification: Data exists in UserDefaults (\(savedData.count) bytes)")
        } else {
            print("❌ Verification failed: Data not found in UserDefaults")
            throw NSError(domain: "StorageError", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to save data locally"])
        }
    }
}

