//
//  ProfileView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var authService = AuthService.shared
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                if let user = authService.currentUser {
                    // Profile Header
                    VStack(spacing: 16) {
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text(user.displayName.prefix(1).uppercased())
                                    .font(.system(size: 40))
                                    .foregroundColor(.blue)
                            )
                        
                        Text(user.displayName)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text(user.email)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    // Sign Out Button
                    Button(action: {
                        viewModel.signOut()
                    }) {
                        Text("auth.sign.out".localized)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 32)
                    
                    // Copyright
                    Text("Created by Cafe Cultura LLC, Miami Florida, 2025")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 16)
                        .padding(.bottom, 40)
                }
            }
            .navigationTitle("profile.title".localized)
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    ProfileView()
}

