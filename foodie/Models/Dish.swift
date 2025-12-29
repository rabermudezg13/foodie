//
//  Dish.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import SwiftUI

struct Dish: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var restaurant: String
    var category: DishCategory
    var rating: Int // 1-5
    var notes: String
    var favoriteIngredients: [String]
    var dateAdded: Date
    var imageData: Data?
    
    init(id: UUID = UUID(),
         name: String,
         restaurant: String,
         category: DishCategory,
         rating: Int = 3,
         notes: String = "",
         favoriteIngredients: [String] = [],
         dateAdded: Date = Date(),
         imageData: Data? = nil) {
        self.id = id
        self.name = name
        self.restaurant = restaurant
        self.category = category
        self.rating = min(max(rating, 1), 5) // Clamp between 1-5
        self.notes = notes
        self.favoriteIngredients = favoriteIngredients
        self.dateAdded = dateAdded
        self.imageData = imageData
    }
}

enum DishCategory: String, Codable, CaseIterable {
    case entrada = "entrada"
    case platoPrincipal = "platoPrincipal"
    case postre = "postre"
    case bebida = "bebida"
    case snack = "snack"
    case otro = "otro"
    
    var localizedName: String {
        switch self {
        case .entrada: return "category.appetizer".localized
        case .platoPrincipal: return "category.main.course".localized
        case .postre: return "category.dessert".localized
        case .bebida: return "category.drink".localized
        case .snack: return "category.snack".localized
        case .otro: return "category.other".localized
        }
    }
    
    var icon: String {
        switch self {
        case .entrada: return "leaf.fill"
        case .platoPrincipal: return "fork.knife"
        case .postre: return "birthday.cake.fill"
        case .bebida: return "cup.and.saucer.fill"
        case .snack: return "tray.fill"
        case .otro: return "circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .entrada: return .green
        case .platoPrincipal: return .blue
        case .postre: return .pink
        case .bebida: return .orange
        case .snack: return .yellow
        case .otro: return .gray
        }
    }
}

