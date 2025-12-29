//
//  AuthService.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import Foundation
import Combine

enum AuthError: Error, LocalizedError {
    case invalidEmail
    case weakPassword
    case emailAlreadyInUse
    case userNotFound
    case wrongPassword
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "auth.error.invalid.email".localized
        case .weakPassword:
            return "auth.error.weak.password".localized
        case .emailAlreadyInUse:
            return "auth.error.email.in.use".localized
        case .userNotFound:
            return "auth.error.user.not.found".localized
        case .wrongPassword:
            return "auth.error.wrong.password".localized
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}

protocol AuthServiceProtocol {
    var currentUser: User? { get }
    var isAuthenticated: Bool { get }
    
    func signIn(email: String, password: String) async throws -> User
    func signUp(email: String, password: String, displayName: String) async throws -> User
    func signOut() throws
    func updateDisplayName(_ name: String) async throws
}

// Mock implementation - Replace with Firebase Auth in production
class AuthService: AuthServiceProtocol, ObservableObject {
    static let shared = AuthService()
    
    @Published private(set) var currentUser: User?
    
    var isAuthenticated: Bool {
        currentUser != nil
    }
    
    private init() {
        // Load saved user session
        if let userData = UserDefaults.standard.data(forKey: "current_user"),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            self.currentUser = user
        }
    }
    
    func signIn(email: String, password: String) async throws -> User {
        // Validation
        guard email.contains("@") else {
            throw AuthError.invalidEmail
        }
        
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        
        // Use email as user ID for CloudKit (in production, use proper auth)
        let userId = email.replacingOccurrences(of: "@", with: "_").replacingOccurrences(of: ".", with: "_")
        
        // Try to fetch user from CloudKit
        let cloudKitService = CloudKitService.shared
        if let existingUser = try? await cloudKitService.fetchUser(userId: userId) {
            currentUser = existingUser
            saveUserLocal(existingUser)
            return existingUser
        }
        
        // If user doesn't exist, create new one
        let user = User(
            id: userId,
            email: email,
            displayName: email.components(separatedBy: "@").first ?? "User"
        )
        
        // Save to CloudKit
        try await cloudKitService.saveUser(user)
        
        currentUser = user
        saveUserLocal(user)
        return user
    }
    
    func signUp(email: String, password: String, displayName: String) async throws -> User {
        // Validation
        guard email.contains("@") else {
            throw AuthError.invalidEmail
        }
        
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        
        // Use email as user ID for CloudKit (in production, use proper auth)
        let userId = email.replacingOccurrences(of: "@", with: "_").replacingOccurrences(of: ".", with: "_")
        
        // Check if user already exists
        let cloudKitService = CloudKitService.shared
        if (try? await cloudKitService.fetchUser(userId: userId)) != nil {
            throw AuthError.emailAlreadyInUse
        }
        
        // Create new user
        let user = User(
            id: userId,
            email: email,
            displayName: displayName.isEmpty ? email.components(separatedBy: "@").first ?? "User" : displayName
        )
        
        // Save to CloudKit
        try await cloudKitService.saveUser(user)
        
        currentUser = user
        saveUserLocal(user)
        return user
    }
    
    func signOut() throws {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: "current_user")
    }
    
    func updateDisplayName(_ name: String) async throws {
        guard var user = currentUser else { return }
        user.displayName = name
        
        // Update in CloudKit
        try await CloudKitService.shared.saveUser(user)
        
        currentUser = user
        saveUserLocal(user)
    }
    
    private func saveUserLocal(_ user: User) {
        if let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: "current_user")
        }
    }
}

