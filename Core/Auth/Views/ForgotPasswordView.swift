//
//  ForgotPasswordVie.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct ForgotPasswordView: View {
    
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var email = ""
    
    // Estado local para manejar el flujo success dentro de esta View
    // No va al ViewModel porque es solo lógica de presentación
    @State private var emailSent = false
    
    var body: some View {
        NavigationStack {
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
                    Text("Reset your password")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Text("FORGOT\nPASSWORD")
                        .font(.system(size: 42, weight: .black))
                        .lineSpacing(2)
                }
                .padding(.bottom, 24)
                
                // El contenido cambia según si el email fue enviado o no
                if emailSent {
                    // Estado de éxito
                    SuccessStateView(email: email) {
                        dismiss()
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    // Estado inicial con formulario
                    FormStateView(
                        email: $email,
                        isLoading: authViewModel.isLoading,
                        errorMessage: authViewModel.errorMessage
                    ) {
                        _Concurrency.Task {
                            let success = await authViewModel.resetPassword(email: email)
                            if success {
                                // Animación suave al transicionar al estado de éxito
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    emailSent = true
                                }
                            }
                        }
                    }
                    .transition(.opacity)
                }
                
                Spacer()
                
                // Sign in link al fondo
                HStack {
                    Spacer()
                    Text("Remember your password?")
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
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Subviews privadas
// Las dividimos en subviews para mantener el body limpio y legible

// Vista del formulario inicial
private struct FormStateView: View {
    @Binding var email: String
    let isLoading: Bool
    let errorMessage: String?
    let onSend: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            Text("Enter your email address and we'll send you a link to reset your password.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.bottom, 32)
            
            CustomTextField(
                label: "EMAIL",
                placeholder: "Enter your email",
                text: $email
            )
            .padding(.bottom, 24)
            
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.bottom, 12)
            }
            
            PrimaryButton(title: "SEND RESET LINK", isLoading: isLoading) {
                onSend()
            }
            .opacity(email.isEmpty ? 0.5 : 1.0)
            .disabled(email.isEmpty)
        }
    }
}

// Vista de éxito después de enviar el link
private struct SuccessStateView: View {
    let email: String
    let onBackToLogin: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            // Ícono de éxito
            ZStack {
                Circle()
                    .fill(Color.black)
                    .frame(width: 64, height: 64)
                Image(systemName: "checkmark")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Check your email")
                    .font(.title2)
                    .fontWeight(.black)
                
                // Muestra el email al que se envió para mayor claridad
                Text("We sent a reset link to **\(email)**. Check your inbox and follow the instructions.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineSpacing(4)
            }
            
            PrimaryButton(title: "BACK TO LOGIN") {
                onBackToLogin()
            }
        }
    }
}

#Preview {
    ContentView()
}
