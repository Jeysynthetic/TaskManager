//
//  User.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Foundation

struct User: Identifiable, Codable {
    let id: String
    var fullName: String
    var email: String
    var avatarInitials: String {
        // Deriva las iniciales del nombre automáticamente
        let parts = fullName.split(separator: " ")
        let initials = parts.compactMap { $0.first }.prefix(2)
        return String(initials).uppercased()
    }
    var isPro: Bool
    var createdAt: Date
}
