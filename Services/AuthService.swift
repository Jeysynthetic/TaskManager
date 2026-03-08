//
//  AuthService.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Foundation

// Protocolo: define el contrato que cualquier servicio de auth debe cumplir
// Esto nos permite testear sin Firebase real
protocol AuthServiceProtocol {
    func signIn(email: String, password: String) async throws -> User
    func signUp(name: String, email: String, password: String) async throws -> User
    func resetPassword(email: String) async throws
    func signOut() throws
}

// Implementación simulada para desarrollar sin Firebase todavía
class MockAuthService: AuthServiceProtocol {
    
    func signIn(email: String, password: String) async throws -> User {
        // Simula un delay de red
        try await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000)

        // Simula error de credenciales incorrectas
        guard email == "test@test.com" && password == "123456" else {
            throw AuthError.invalidCredentials
        }
        
        return User(
            id: UUID().uuidString,
            fullName: "John Doe",
            email: email,
            isPro: true,
            createdAt: Date()
        )
    }
    
    func signUp(name: String, email: String, password: String) async throws -> User {
        try await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000)
        return User(
            id: UUID().uuidString,
            fullName: name,
            email: email,
            isPro: false,
            createdAt: Date()
        )
    }
    
    func resetPassword(email: String) async throws {
        try await _Concurrency.Task.sleep(nanoseconds: 800_000_000)
        // En Mock simplemente no hace nada, simula éxito
    }
    
    func signOut() throws {
        // Nada por ahora
    }
}

// Errores específicos de autenticación
enum AuthError: LocalizedError {
    case invalidCredentials
    case emailAlreadyInUse
    case weakPassword
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Email o contraseña incorrectos"
        case .emailAlreadyInUse: return "Este email ya está registrado"
        case .weakPassword: return "La contraseña debe tener al menos 6 caracteres"
        case .networkError: return "Error de conexión, intenta de nuevo"
        }
    }
}
