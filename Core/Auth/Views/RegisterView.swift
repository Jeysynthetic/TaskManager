//
//  RegisterView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct RegisterView: View {
    
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var acceptedTerms = false
    
    // Validaciones locales en tiempo real (feedback inmediato al usuario)
    private var isFormValid: Bool {
        !fullName.isEmpty &&
        Validators.isValidEmail(email) &&
        Validators.isValidPassword(password) &&
        Validators.passwordsMatch(password, confirmPassword) &&
        acceptedTerms
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                
                // Back button
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.left")
                        Text("BACK")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .tracking(1.2)
                    }
                    .foregroundColor(.primary)
                }
                .padding(.bottom, 32)
                
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Create account")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Text("REGISTER")
                        .font(.system(size: 48, weight: .black))
                }
                .padding(.bottom, 40)
                
                // Formulario
                VStack(spacing: 20) {
                    CustomTextField(
                        label: "FULL NAME",
                        placeholder: "Enter your name",
                        text: $fullName
                    )
                    
                    CustomTextField(
                        label: "EMAIL",
                        placeholder: "Enter your email",
                        text: $email
                    )
                    
                    // Campo de password con validación visual en tiempo real
                    VStack(alignment: .leading, spacing: 4) {
                        CustomTextField(
                            label: "PASSWORD",
                            placeholder: "Create a password",
                            text: $password,
                            isSecure: true
                        )
                        // Muestra hint solo cuando el usuario empieza a escribir
                        if !password.isEmpty && !Validators.isValidPassword(password) {
                            Text("Minimum 6 characters")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                    
                    // Campo de confirmación con validación visual
                    VStack(alignment: .leading, spacing: 4) {
                        CustomTextField(
                            label: "CONFIRM PASSWORD",
                            placeholder: "Confirm your password",
                            text: $confirmPassword,
                            isSecure: true
                        )
                        if !confirmPassword.isEmpty && !Validators.passwordsMatch(password, confirmPassword) {
                            Text("Passwords don't match")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Terms & Privacy checkbox
                    HStack(alignment: .top, spacing: 12) {
                        Button {
                            acceptedTerms.toggle()
                        } label: {
                            Image(systemName: acceptedTerms ? "checkmark.square.fill" : "square")
                                .foregroundColor(acceptedTerms ? .primary : .gray)
                                .font(.system(size: 20))
                        }
                        
                        // Texto con partes tappables para Terms y Privacy
                        Group {
                            Text("I agree to the ")
                                .foregroundColor(.gray) +
                            Text("Terms")
                                .fontWeight(.bold)
                                .foregroundColor(.primary) +
                            Text(" & ")
                                .foregroundColor(.gray) +
                            Text("Privacy Policy")
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                        }
                        .font(.footnote)
                    }
                    .padding(.top, 4)
                }
                .padding(.bottom, 32)
                
                // Error message del ViewModel
                if let error = authViewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.bottom, 12)
                }
                
                // Create Account button — deshabilitado si el form no es válido
                PrimaryButton(
                    title: "CREATE ACCOUNT",
                    isLoading: authViewModel.isLoading
                ) {
                    Task {
                        await authViewModel.signUp(
                            name: fullName,
                            email: email,
                            password: password,
                            confirmPassword: confirmPassword
                        )
                    }
                }
                // Opacidad reducida como feedback visual cuando está deshabilitado
                .opacity(isFormValid ? 1.0 : 0.5)
                .disabled(!isFormValid)
                
                Spacer(minLength: 40)
                
                // Sign in link
                HStack {
                    Spacer()
                    Text("Already have an account?")
                        .font(.footnote)
                        .foregroundColor(.gray)
                    Button("Sign in") {
                        dismiss()
                    }
                    .font(.footnote)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    Spacer()
                }
            }
            .padding(24)
        }
        // Oculta la navigation bar nativa porque manejamos el back button manual
        .navigationBarHidden(true)
    }
}

#Preview {
    ContentView()
}
