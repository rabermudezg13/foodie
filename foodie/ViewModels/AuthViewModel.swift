//
//  AuthViewModel.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var displayName = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    
    private let authService: AuthServiceProtocol
    
    init(authService: AuthServiceProtocol? = nil) {
        if let service = authService {
            self.authService = service
        } else {
            self.authService = AuthService.shared
        }
        self.isAuthenticated = self.authService.isAuthenticated
    }
    
    func signIn() async {
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await authService.signIn(email: email, password: password)
            isAuthenticated = authService.isAuthenticated
        } catch {
            errorMessage = (error as? AuthError)?.errorDescription ?? error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signUp() async {
        isLoading = true
        errorMessage = nil
        
        do {
            _ = try await authService.signUp(email: email, password: password, displayName: displayName)
            isAuthenticated = authService.isAuthenticated
        } catch {
            errorMessage = (error as? AuthError)?.errorDescription ?? error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signOut() {
        do {
            try authService.signOut()
            email = ""
            password = ""
            displayName = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var isValidEmail: Bool {
        email.contains("@") && email.contains(".")
    }
    
    var isValidPassword: Bool {
        password.count >= 6
    }
}

