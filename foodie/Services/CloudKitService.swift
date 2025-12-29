//
//  CloudKitService.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import CloudKit

enum CloudKitError: Error, LocalizedError {
    case recordNotFound
    case networkError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .recordNotFound:
            return "Record not found"
        case .networkError:
            return "Network error. Please check your connection."
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}

class CloudKitService {
    static let shared = CloudKitService()
    
    private let container: CKContainer
    private let privateDatabase: CKDatabase
    private let publicDatabase: CKDatabase
    
    private init() {
        // Use default container - will be configured in Xcode with your Team ID
        container = CKContainer.default()
        privateDatabase = container.privateCloudDatabase
        publicDatabase = container.publicCloudDatabase
    }
    
    // MARK: - User Operations
    
    func saveUser(_ user: User) async throws {
        let recordID = CKRecord.ID(recordName: user.id)
        let record = CKRecord(recordType: "User", recordID: recordID)
        
        record["email"] = user.email
        record["displayName"] = user.displayName
        record["profileImageURL"] = user.profileImageURL
        record["createdAt"] = user.createdAt
        
        _ = try await privateDatabase.save(record)
    }
    
    func fetchUser(userId: String) async throws -> User? {
        let recordID = CKRecord.ID(recordName: userId)
        
        do {
            let record = try await privateDatabase.record(for: recordID)
            return userFromRecord(record)
        } catch {
            if let ckError = error as? CKError, ckError.code == .unknownItem {
                return nil
            }
            throw CloudKitError.unknown(error)
        }
    }
    
    // MARK: - Dish Operations
    
    func saveDish(_ dish: Dish, userId: String) async throws {
        let recordID = CKRecord.ID(recordName: dish.id.uuidString)
        let record = CKRecord(recordType: "Dish", recordID: recordID)
        
        record["userId"] = userId
        record["name"] = dish.name
        record["restaurant"] = dish.restaurant
        record["category"] = dish.category.rawValue
        record["rating"] = dish.rating
        record["notes"] = dish.notes
        record["favoriteIngredients"] = dish.favoriteIngredients
        record["dateAdded"] = dish.dateAdded
        
        if let imageData = dish.imageData {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try? imageData.write(to: tempURL)
            record["image"] = CKAsset(fileURL: tempURL)
        }
        
        _ = try await privateDatabase.save(record)
    }
    
    func fetchDishes(userId: String) async throws -> [Dish] {
        let predicate = NSPredicate(format: "userId == %@", userId)
        let query = CKQuery(recordType: "Dish", predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "dateAdded", ascending: false)]
        
        let (matchResults, _) = try await privateDatabase.records(matching: query)
        
        var dishes: [Dish] = []
        for (_, result) in matchResults {
            switch result {
            case .success(let record):
                if let dish = dishFromRecord(record) {
                    dishes.append(dish)
                }
            case .failure(let error):
                print("Error fetching dish: \(error)")
            }
        }
        
        return dishes
    }
    
    func deleteDish(_ dishId: String) async throws {
        let recordID = CKRecord.ID(recordName: dishId)
        _ = try await privateDatabase.deleteRecord(withID: recordID)
    }
    
    // MARK: - Shared Dish Operations
    
    func shareDish(_ dish: Dish, userId: String, userName: String, userEmail: String) async throws {
        let recordID = CKRecord.ID(recordName: "\(userId)_\(dish.id.uuidString)")
        let record = CKRecord(recordType: "SharedDish", recordID: recordID)
        
        record["dishId"] = dish.id.uuidString
        record["userId"] = userId
        record["userName"] = userName
        record["userEmail"] = userEmail
        record["dishName"] = dish.name
        record["restaurant"] = dish.restaurant
        record["category"] = dish.category.rawValue
        record["rating"] = dish.rating
        record["notes"] = dish.notes
        record["favoriteIngredients"] = dish.favoriteIngredients
        record["sharedAt"] = Date()
        
        if let imageData = dish.imageData {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try? imageData.write(to: tempURL)
            record["image"] = CKAsset(fileURL: tempURL)
        }
        
        _ = try await publicDatabase.save(record)
    }
    
    func unshareDish(dishId: String, userId: String) async throws {
        let recordID = CKRecord.ID(recordName: "\(userId)_\(dishId)")
        _ = try await publicDatabase.deleteRecord(withID: recordID)
    }
    
    func fetchSharedDishes() async throws -> [SharedDish] {
        let query = CKQuery(recordType: "SharedDish", predicate: NSPredicate(value: true))
        query.sortDescriptors = [NSSortDescriptor(key: "sharedAt", ascending: false)]
        
        let (matchResults, _) = try await publicDatabase.records(matching: query)
        
        var sharedDishes: [SharedDish] = []
        for (_, result) in matchResults {
            switch result {
            case .success(let record):
                if let sharedDish = sharedDishFromRecord(record) {
                    sharedDishes.append(sharedDish)
                }
            case .failure(let error):
                print("Error fetching shared dish: \(error)")
            }
        }
        
        return sharedDishes
    }
    
    func isDishShared(dishId: String, userId: String) async throws -> Bool {
        let recordID = CKRecord.ID(recordName: "\(userId)_\(dishId)")
        
        do {
            _ = try await publicDatabase.record(for: recordID)
            return true
        } catch {
            if let ckError = error as? CKError, ckError.code == .unknownItem {
                return false
            }
            throw CloudKitError.unknown(error)
        }
    }
    
    // MARK: - Helper Methods
    
    private func userFromRecord(_ record: CKRecord) -> User? {
        guard let email = record["email"] as? String,
              let displayName = record["displayName"] as? String else {
            return nil
        }
        
        return User(
            id: record.recordID.recordName,
            email: email,
            displayName: displayName,
            profileImageURL: record["profileImageURL"] as? String,
            createdAt: record["createdAt"] as? Date ?? Date()
        )
    }
    
    private func dishFromRecord(_ record: CKRecord) -> Dish? {
        guard let name = record["name"] as? String,
              let restaurant = record["restaurant"] as? String,
              let categoryString = record["category"] as? String,
              let category = DishCategory(rawValue: categoryString),
              let rating = record["rating"] as? Int,
              let notes = record["notes"] as? String,
              let dateAdded = record["dateAdded"] as? Date,
              let id = UUID(uuidString: record.recordID.recordName) else {
            return nil
        }
        
        let favoriteIngredients = record["favoriteIngredients"] as? [String] ?? []
        
        var imageData: Data?
        if let asset = record["image"] as? CKAsset,
           let url = asset.fileURL,
           let data = try? Data(contentsOf: url) {
            imageData = data
        }
        
        return Dish(
            id: id,
            name: name,
            restaurant: restaurant,
            category: category,
            rating: rating,
            notes: notes,
            favoriteIngredients: favoriteIngredients,
            dateAdded: dateAdded,
            imageData: imageData
        )
    }
    
    private func sharedDishFromRecord(_ record: CKRecord) -> SharedDish? {
        guard let dishId = record["dishId"] as? String,
              let userId = record["userId"] as? String,
              let userName = record["userName"] as? String,
              let userEmail = record["userEmail"] as? String,
              let dishName = record["dishName"] as? String,
              let restaurant = record["restaurant"] as? String,
              let category = record["category"] as? String,
              let rating = record["rating"] as? Int,
              let notes = record["notes"] as? String,
              let sharedAt = record["sharedAt"] as? Date else {
            return nil
        }
        
        let favoriteIngredients = record["favoriteIngredients"] as? [String] ?? []
        
        var imageData: Data?
        if let asset = record["image"] as? CKAsset,
           let url = asset.fileURL,
           let data = try? Data(contentsOf: url) {
            imageData = data
        }
        
        return SharedDish(
            id: record.recordID.recordName,
            dishId: dishId,
            userId: userId,
            userName: userName,
            userEmail: userEmail,
            dishName: dishName,
            restaurant: restaurant,
            category: category,
            rating: rating,
            notes: notes,
            favoriteIngredients: favoriteIngredients,
            imageData: imageData,
            sharedAt: sharedAt
        )
    }
}

