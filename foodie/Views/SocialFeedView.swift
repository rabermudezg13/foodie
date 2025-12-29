//
//  SocialFeedView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct SocialFeedView: View {
    @StateObject private var viewModel = SocialFeedViewModel()
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading && viewModel.sharedDishes.isEmpty {
                    ProgressView()
                } else if viewModel.sharedDishes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("social.no.shared.dishes".localized)
                            .foregroundColor(.secondary)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.sharedDishes) { sharedDish in
                                SharedDishCardView(sharedDish: sharedDish)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("social.feed.title".localized)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.refresh()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task {
                await viewModel.loadSharedDishes()
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }
}

struct SharedDishCardView: View {
    let sharedDish: SharedDish
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // User Info
            HStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(sharedDish.userName.prefix(1).uppercased())
                            .font(.headline)
                            .foregroundColor(.blue)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(sharedDish.userName)
                        .font(.headline)
                    Text(sharedDish.sharedAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Dish Image
            if let imageData = sharedDish.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 200)
                    .cornerRadius(12)
                    .clipped()
            }
            
            // Dish Info
            VStack(alignment: .leading, spacing: 8) {
                Text(sharedDish.dishName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(sharedDish.restaurant)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Rating
                HStack(spacing: 4) {
                    ForEach(0..<5) { index in
                        Image(systemName: index < sharedDish.rating ? "star.fill" : "star")
                            .foregroundColor(.yellow)
                            .font(.caption)
                    }
                }
                
                // Category
                Text(sharedDish.category)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
                
                // Favorite Ingredients
                if !sharedDish.favoriteIngredients.isEmpty {
                    Text("form.favorite.ingredients".localized)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(sharedDish.favoriteIngredients, id: \.self) { ingredient in
                                Text(ingredient)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
                
                // Notes
                if !sharedDish.notes.isEmpty {
                    Text(sharedDish.notes)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    SocialFeedView()
}


