//
//  MainTabView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                TabView {
                    DishListView()
                        .tabItem {
                            Label("My Dishes", systemImage: "fork.knife")
                        }
                    
                    SocialFeedView()
                        .tabItem {
                            Label("social.feed.title".localized, systemImage: "person.2.fill")
                        }
                    
                    ProfileView()
                        .tabItem {
                            Label("profile.title".localized, systemImage: "person.circle")
                        }
                }
            } else {
                LoginView()
            }
        }
    }
}

#Preview {
    MainTabView()
}

