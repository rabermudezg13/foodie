//
//  SocialFeedViewModel.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class SocialFeedViewModel: ObservableObject {
    @Published var sharedDishes: [SharedDish] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let socialService: SocialServiceProtocol
    private let authService: AuthServiceProtocol
    
    init(socialService: SocialServiceProtocol? = nil,
         authService: AuthServiceProtocol? = nil) {
        if let service = socialService {
            self.socialService = service
        } else {
            self.socialService = SocialService.shared
        }
        
        if let service = authService {
            self.authService = service
        } else {
            // Access shared instance safely from MainActor context
            self.authService = AuthService.shared
        }
    }
    
    func loadSharedDishes() async {
        isLoading = true
        errorMessage = nil
        
        do {
            sharedDishes = try await socialService.getSharedDishes()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func refresh() async {
        await loadSharedDishes()
    }
}

