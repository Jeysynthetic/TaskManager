//
//  CustomTextField.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct CustomTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    
    @State private var isPasswordVisible = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(1.5)  // Letter spacing como en tu diseño
                .foregroundColor(.primary)
            
            HStack {
                Group {
                    if isSecure && !isPasswordVisible {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .autocapitalization(.none)
                .disableAutocorrection(true)
                
                // Botón de mostrar/ocultar solo en campos de contraseña
                if isSecure {
                    Button {
                        isPasswordVisible.toggle()
                    } label: {
                        Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(14)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
}
