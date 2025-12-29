//
//  DishListView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct DishListView: View {
    @StateObject private var viewModel = DishListViewModel()
    @StateObject private var authService = AuthService.shared
    @State private var showAddDish = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    TextField("search.placeholder".localized, text: $viewModel.searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !viewModel.searchText.isEmpty {
                        Button(action: {
                            viewModel.searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                
                // Category Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterButton(
                            title: "filter.all".localized,
                            isSelected: viewModel.selectedCategory == nil,
                            count: viewModel.dishes.count
                        ) {
                            viewModel.selectedCategory = nil
                        }
                        
                        ForEach(DishCategory.allCases, id: \.self) { category in
                            CategoryFilterButton(
                                title: category.localizedName,
                                isSelected: viewModel.selectedCategory == category,
                                count: viewModel.categoryCounts[category] ?? 0,
                                color: category.color
                            ) {
                                viewModel.selectedCategory = viewModel.selectedCategory == category ? nil : category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                // Dishes List
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.filteredDishes.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text(viewModel.searchText.isEmpty ? "empty.no.dishes".localized : "empty.no.results".localized)
                            .foregroundColor(.secondary)
                        if viewModel.searchText.isEmpty {
                            Button("button.add.first.dish".localized) {
                                showAddDish = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(viewModel.filteredDishes) { dish in
                            NavigationLink(destination: DishDetailView(dish: dish, viewModel: viewModel)) {
                                DishRowView(dish: dish)
                            }
                        }
                        .onDelete { indexSet in
                            Task {
                                for index in indexSet {
                                    await viewModel.deleteDish(viewModel.filteredDishes[index])
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("app.title".localized)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        if authService.isAuthenticated {
                            showAddDish = true
                        } else {
                            print("⚠️ User not authenticated, cannot add dish")
                        }
                    }) {
                        Image(systemName: "plus")
                    }
                    .disabled(!authService.isAuthenticated)
                }
            }
            .sheet(isPresented: $showAddDish) {
                DishFormView(viewModel: viewModel)
            }
            .task {
                await viewModel.loadDishes()
            }
            .refreshable {
                await viewModel.loadDishes()
            }
        }
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let count: Int
    var color: Color = .blue
    
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                Text("(\(count))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? color.opacity(0.2) : Color(.systemGray6))
            .foregroundColor(isSelected ? color : .primary)
            .cornerRadius(20)
        }
    }
}

struct DishRowView: View {
    let dish: Dish
    
    var body: some View {
        HStack(spacing: 12) {
            // Image
            if let imageData = dish.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 60, height: 60)
                    .cornerRadius(8)
                    .clipped()
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(dish.category.color.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: dish.category.icon)
                            .foregroundColor(dish.category.color)
                    )
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(dish.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(dish.restaurant)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    ForEach(0..<5) { index in
                        Image(systemName: index < dish.rating ? "star.fill" : "star")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
            }
            
            Spacer()
            
            // Category Badge
            Text(dish.category.localizedName)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(dish.category.color.opacity(0.2))
                .foregroundColor(dish.category.color)
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DishListView()
}

