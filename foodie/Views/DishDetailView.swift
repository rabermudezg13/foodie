//
//  DishDetailView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct DishDetailView: View {
    let dish: Dish
    @ObservedObject var viewModel: DishListViewModel
    @State private var showEditForm = false
    @State private var isShared = false
    @State private var isSharing = false
    @StateObject private var authService = AuthService.shared
    private let socialService = SocialService.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Image
                if let imageData = dish.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 250)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(dish.category.color.opacity(0.2))
                        .frame(height: 250)
                        .overlay(
                            Image(systemName: dish.category.icon)
                                .font(.system(size: 60))
                                .foregroundColor(dish.category.color)
                        )
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(dish.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(dish.restaurant)
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        // Rating
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < dish.rating ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                            }
                            Text("\(dish.rating)/5")
                                .foregroundColor(.secondary)
                        }
                        
                        // Category Badge
                        HStack {
                            Image(systemName: dish.category.icon)
                            Text(dish.category.localizedName)
                        }
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(dish.category.color.opacity(0.2))
                        .foregroundColor(dish.category.color)
                        .cornerRadius(12)
                    }
                    
                    Divider()
                    
                    // Favorite Ingredients
                    if !dish.favoriteIngredients.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("form.favorite.ingredients".localized)
                                .font(.headline)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                                ForEach(dish.favoriteIngredients, id: \.self) { ingredient in
                                    Text(ingredient)
                                        .font(.subheadline)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.1))
                                        .foregroundColor(.blue)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    // Notes
                    if !dish.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("form.notes".localized)
                                .font(.headline)
                            Text(dish.notes)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Date Added
                    Text("detail.registered.on".localized.replacingOccurrences(of: "%@", with: dish.dateAdded.formatted(date: .long, time: .omitted)))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    if isSharing {
                        ProgressView()
                    } else {
                        Button(isShared ? "social.unshare".localized : "social.share".localized) {
                            Task {
                                await toggleShare()
                            }
                        }
                    }
                    
                    Button("button.edit".localized) {
                        showEditForm = true
                    }
                }
            }
        }
        .task {
            await checkIfShared()
        }
        .sheet(isPresented: $showEditForm) {
            DishFormView(dish: dish, viewModel: viewModel)
        }
    }
    
    private func toggleShare() async {
        isSharing = true
        guard let user = authService.currentUser else {
            isSharing = false
            return
        }
        
        do {
            if isShared {
                try await socialService.unshareDish(dish.id.uuidString, userId: user.id)
                isShared = false
            } else {
                try await socialService.shareDish(
                    dish,
                    userId: user.id,
                    userName: user.displayName,
                    userEmail: user.email
                )
                isShared = true
            }
        } catch {
            print("Error sharing dish: \(error)")
        }
        
        isSharing = false
    }
    
    private func checkIfShared() async {
        guard let userId = authService.currentUser?.id else { return }
        
        do {
            isShared = try await socialService.isDishShared(dish.id.uuidString, userId: userId)
        } catch {
            print("Error checking share status: \(error)")
        }
    }
}

#Preview {
    NavigationView {
        DishDetailView(
            dish: Dish(
                name: "Pasta Carbonara",
                restaurant: "Trattoria Bella",
                category: .platoPrincipal,
                rating: 5,
                notes: "La mejor carbonara que he probado. El queso estaba perfecto.",
                favoriteIngredients: ["Pancetta", "Parmesano", "Huevo"]
            ),
            viewModel: DishListViewModel()
        )
    }
}

