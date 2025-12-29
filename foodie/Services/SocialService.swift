//
//  SocialService.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation

protocol SocialServiceProtocol {
    func shareDish(_ dish: Dish, userId: String, userName: String, userEmail: String) async throws
    func unshareDish(_ dishId: String, userId: String) async throws
    func getSharedDishes() async throws -> [SharedDish]
    func getSharedDishesByUser(_ userId: String) async throws -> [SharedDish]
    func isDishShared(_ dishId: String, userId: String) async throws -> Bool
}

class SocialService: SocialServiceProtocol {
    static let shared = SocialService()
    
    private let cloudKitService = CloudKitService.shared
    
    private init() {}
    
    func shareDish(_ dish: Dish, userId: String, userName: String, userEmail: String) async throws {
        try await cloudKitService.shareDish(dish, userId: userId, userName: userName, userEmail: userEmail)
    }
    
    func unshareDish(_ dishId: String, userId: String) async throws {
        try await cloudKitService.unshareDish(dishId: dishId, userId: userId)
    }
    
    func getSharedDishes() async throws -> [SharedDish] {
        return try await cloudKitService.fetchSharedDishes()
    }
    
    func getSharedDishesByUser(_ userId: String) async throws -> [SharedDish] {
        let allShared = try await cloudKitService.fetchSharedDishes()
        return allShared.filter { $0.userId == userId }
    }
    
    func isDishShared(_ dishId: String, userId: String) async throws -> Bool {
        return try await cloudKitService.isDishShared(dishId: dishId, userId: userId)
    }
}

