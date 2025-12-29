//
//  User.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation

struct User: Identifiable, Codable {
    let id: String
    var email: String
    var displayName: String
    var profileImageURL: String?
    var createdAt: Date
    
    init(id: String, email: String, displayName: String, profileImageURL: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.profileImageURL = profileImageURL
        self.createdAt = createdAt
    }
}

struct SharedDish: Identifiable, Codable {
    let id: String
    let dishId: String
    let userId: String
    let userName: String
    let userEmail: String
    let dishName: String
    let restaurant: String
    let category: String
    let rating: Int
    let notes: String
    let favoriteIngredients: [String]
    let imageData: Data?
    let sharedAt: Date
    
    init(id: String = UUID().uuidString,
         dishId: String,
         userId: String,
         userName: String,
         userEmail: String,
         dishName: String,
         restaurant: String,
         category: String,
         rating: Int,
         notes: String,
         favoriteIngredients: [String],
         imageData: Data? = nil,
         sharedAt: Date = Date()) {
        self.id = id
        self.dishId = dishId
        self.userId = userId
        self.userName = userName
        self.userEmail = userEmail
        self.dishName = dishName
        self.restaurant = restaurant
        self.category = category
        self.rating = rating
        self.notes = notes
        self.favoriteIngredients = favoriteIngredients
        self.imageData = imageData
        self.sharedAt = sharedAt
    }
}


