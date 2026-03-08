//
//  Login.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct LoginView: View {
    
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var showForgotPassword = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome back")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Text("LOGIN")
                            .font(.system(size: 48, weight: .black))
                    }
                    .padding(.bottom, 40)
                    
                    // Formulario
                    VStack(spacing: 20) {
                        CustomTextField(
                            label: "EMAIL",
                            placeholder: "Enter your email",
                            text: $email
                        )
                        
                        CustomTextField(
                            label: "PASSWORD",
                            placeholder: "••••••••",
                            text: $password,
                            isSecure: true
                        )
                        
                        // Forgot password
                        HStack {
                            Spacer()
                            Button("Forgot password?") {
                                showForgotPassword = true
                            }
                            .font(.footnote)
                            .foregroundColor(.primary)
                        }
                    }
                    .padding(.bottom, 32)
                    
                    // Error message
                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.bottom, 12)
                    }
                    
                    // Sign in button
                    PrimaryButton(title: "SIGN IN", isLoading: authViewModel.isLoading) {
                        _Concurrency.Task {
                            await authViewModel.signIn(email: email, password: password)
                        }
                    }
                    .padding(.bottom, 24)
                    
                    // Divider OR
                    HStack {
                        Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                        Text("OR").font(.caption).foregroundColor(.gray).padding(.horizontal, 8)
                        Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                    }
                    .padding(.bottom, 24)
                    
                    // Social buttons
                    HStack(spacing: 12) {
                        SocialButton(icon: "g.circle.fill", label: "Google") {
                            // Google Sign In — lo agregamos con Firebase después
                        }
                        SocialButton(icon: "apple.logo", label: "Apple") {
                            // Apple Sign In
                        }
                    }
                    
                    Spacer(minLength: 40)
                    
                    // Sign up link
                    HStack {
                        Spacer()
                        Text("Don't have an account?")
                            .font(.footnote)
                            .foregroundColor(.gray)
                        Button("Sign up") {
                            showRegister = true
                        }
                        .font(.footnote)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        Spacer()
                    }
                }
                .padding(24)
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView()
            }
            .sheet(isPresented: $showForgotPassword) {
                ForgotPasswordView()
            }
        }
    }
}

// Componente local para los botones de Google y Apple
private struct SocialButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(label)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.4), lineWidth: 1)
            )
        }
        .foregroundColor(.primary)
    }
}

#Preview {
    ContentView()
}
