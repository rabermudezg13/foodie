//
//  LoginView.swift
//  foodie
//
//  Created by Rodrigo Bermudez on 12/28/25.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @StateObject private var authService = AuthService.shared
    @State private var isSignUp = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Logo/Title
            VStack(spacing: 8) {
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                Text("app.title".localized)
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }
            .padding(.top, 60)
            
            // Form
            VStack(spacing: 16) {
                TextField("auth.email".localized, text: $viewModel.email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                SecureField("auth.password".localized, text: $viewModel.password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                if isSignUp {
                    TextField("auth.display.name".localized, text: $viewModel.displayName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }
                
                Button(action: {
                    Task {
                        if isSignUp {
                            await viewModel.signUp()
                        } else {
                            await viewModel.signIn()
                        }
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text(isSignUp ? "auth.sign.up".localized : "auth.sign.in".localized)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.isValidEmail || !viewModel.isValidPassword || viewModel.isLoading)
                
                Button(action: {
                    isSignUp.toggle()
                    viewModel.errorMessage = nil
                }) {
                    Text(isSignUp ? "auth.have.account".localized : "auth.no.account".localized)
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}

#Preview {
    LoginView()
}

