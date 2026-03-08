//
//  Validators.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import Foundation

struct Validators {
    
    static func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
        return email.range(of: pattern, options: .regularExpression) != nil
    }
    
    static func isValidPassword(_ password: String) -> Bool {
        return password.count >= 6
    }
    
    static func passwordsMatch(_ p1: String, _ p2: String) -> Bool {
        return p1 == p2
    }
}
