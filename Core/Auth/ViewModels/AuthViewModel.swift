//
//  AuthViewModel.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Foundation
import Combine

// El estado de autenticación como enum, limpio y claro
enum AuthState {
    case loading
    case authenticated(User)
    case unauthenticated
}

@MainActor // Todo lo que cambie @Published se hace en el hilo principal
class AuthViewModel: ObservableObject {
    
    @Published var authState: AuthState = .loading
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let authService: AuthServiceProtocol
    
    // Inyectamos el servicio — después cambias MockAuthService por FirebaseAuthService
    @MainActor
    init(authService: AuthServiceProtocol = MockAuthService()) {
        self.authService = authService
        checkSession()
    }
    
    // Verifica si ya hay sesión activa al abrir la app
    private func checkSession() {
        // Por ahora siempre va a unauthenticated
        // Con Firebase harás: Auth.auth().currentUser
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.authState = .unauthenticated
        }
    }
    
    func signIn(email: String, password: String) async {
        // Validaciones antes de llamar al servicio
        guard Validators.isValidEmail(email) else {
            errorMessage = "Ingresa un email válido"
            return
        }
        guard Validators.isValidPassword(password) else {
            errorMessage = "La contraseña debe tener al menos 6 caracteres"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.signIn(email: email, password: password)
            authState = .authenticated(user)
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signUp(name: String, email: String, password: String, confirmPassword: String) async {
        guard !name.isEmpty else {
            errorMessage = "Ingresa tu nombre completo"
            return
        }
        guard Validators.isValidEmail(email) else {
            errorMessage = "Ingresa un email válido"
            return
        }
        guard Validators.isValidPassword(password) else {
            errorMessage = "Contraseña muy corta, mínimo 6 caracteres"
            return
        }
        guard Validators.passwordsMatch(password, confirmPassword) else {
            errorMessage = "Las contraseñas no coinciden"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.signUp(name: name, email: email, password: password)
            authState = .authenticated(user)
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func resetPassword(email: String) async -> Bool {
        guard Validators.isValidEmail(email) else {
            errorMessage = "Ingresa un email válido"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await authService.resetPassword(email: email)
            isLoading = false
            return true // éxito
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }
    
    func signOut() {
        try? authService.signOut()
        authState = .unauthenticated
    }
}
