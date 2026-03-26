//
//  InviteView.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 24/2/26.
//

import SwiftUI

struct InviteView: View {
    
    @ObservedObject var viewModel: TeamViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var inviteEmail = ""
    @State private var showCopiedFeedback = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    
                    // MARK: Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("INVITE")
                            .font(.system(size: 42, weight: .black))
                    }
                    .padding(.top, 8)
                    
                    // MARK: QR Code
                    QRSectionView(
                        inviteLink: viewModel.inviteLink,
                        onGenerate: { viewModel.generateInviteLink() }
                    )
                    
                    // MARK: Share link
                    if let link = viewModel.inviteLink {
                        LinkShareSection(
                            link: link,
                            showCopiedFeedback: $showCopiedFeedback
                        )
                    }
                    
                    // MARK: Invite by email
                    EmailInviteSection(
                        email: $inviteEmail,
                        isSending: viewModel.isSendingInvite,
                        emailSent: viewModel.inviteEmailSent
                    ) {
                        _Concurrency.Task {
                            await viewModel.sendInviteByEmail(inviteEmail)
                            if viewModel.inviteEmailSent {
                                inviteEmail = ""
                            }
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
            }
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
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
                }
            }
            // Feedback de "Copied!"
            .overlay(alignment: .top) {
                if showCopiedFeedback {
                    Text("Link copied!")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                        .padding(.top, 16)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(duration: 0.3), value: showCopiedFeedback)
        }
        .onAppear {
            // Genera el link al abrir la pantalla si no existe
            if viewModel.inviteLink == nil {
                viewModel.generateInviteLink()
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - QR Section

private struct QRSectionView: View {
    let inviteLink: InviteLink?
    let onGenerate: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            
            if let link = inviteLink {
                // QR Code generado con el link
                QRCodeView(content: link.url)
                    .frame(width: 180, height: 180)
                    .frame(maxWidth: .infinity)
                
                Text(link.expiryLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                // Placeholder mientras genera
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .frame(width: 180, height: 180)
                    .overlay(ProgressView())
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

// QR Code generado con SF Symbols (la versión real usará CoreImage)
private struct QRCodeView: View {
    let content: String
    
    var body: some View {
        ZStack {
            // Fondo blanco con borde
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 12)
            
            // QR generado con CoreImage
            if let qrImage = generateQR(from: content) {
                Image(uiImage: qrImage)
                    .interpolation(.none)   // Importante: sin suavizado para QR nítido
                    .resizable()
                    .scaledToFit()
                    .padding(16)
            } else {
                Image(systemName: "qrcode")
                    .font(.system(size: 100))
                    .foregroundColor(.black)
            }
        }
    }
    
    // Genera el QR real usando CoreImage (sin librerías externas)
    private func generateQR(from string: String) -> UIImage? {
        guard let data = string.data(using: .utf8),
              let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        
        guard let outputImage = filter.outputImage else { return nil }
        
        // Escala el QR para que se vea nítido
        let scale = 10.0
        let scaledImage = outputImage.transformed(
            by: CGAffineTransform(scaleX: scale, y: scale)
        )
        
        return UIImage(ciImage: scaledImage)
    }
}

// MARK: - Link Share Section

private struct LinkShareSection: View {
    let link: InviteLink
    @Binding var showCopiedFeedback: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            // Divider "OR"
            HStack {
                Rectangle().frame(height: 1).foregroundColor(Color(.systemGray4))
                Text("OR").font(.caption).foregroundColor(.secondary).padding(.horizontal, 8)
                Rectangle().frame(height: 1).foregroundColor(Color(.systemGray4))
            }
            
            Text("SHARE INVITE LINK")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(1.5)
                .foregroundColor(.secondary)
            
            // Campo con el link y botón de copiar
            HStack {
                Text(link.url)
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                Spacer()
                
                Button {
                    UIPasteboard.general.string = "https://\(link.url)"
                    showCopiedFeedback = true
                    // Oculta el feedback después de 2 segundos
                    _Concurrency.Task {
                        try? await _Concurrency.Task.sleep(nanoseconds: 2_000_000_000)
                        showCopiedFeedback = false
                    }
                } label: {
                    Image(systemName: "doc.on.doc")
                        .foregroundColor(.primary)
                }
            }
            .padding(14)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            // Botones Share y Email
            HStack(spacing: 12) {
                // Share nativo de iOS (AirDrop, WhatsApp, etc.)
                ShareLink(item: "https://\(link.url)") {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.left.fill")
                        Text("SHARE")
                            .font(.system(size: 14, weight: .bold))
                            .tracking(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                // Abrir en Mail
                Button {
                    let subject = "You're invited to collaborate"
                    let body = "Join me on Tasks: https://\(link.url)"
                    let mailURL = URL(string: "mailto:?subject=\(subject)&body=\(body)"
                        .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")
                    if let url = mailURL { UIApplication.shared.open(url) }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "envelope")
                        Text("EMAIL")
                            .font(.system(size: 14, weight: .bold))
                            .tracking(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(.systemGray3), lineWidth: 1.5)
                    )
                    .foregroundColor(.primary)
                }
            }
        }
    }
}

// MARK: - Email Invite Section

private struct EmailInviteSection: View {
    @Binding var email: String
    let isSending: Bool
    let emailSent: Bool
    let onSend: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("INVITE BY EMAIL")
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(1.5)
                .foregroundColor(.secondary)
            
            TextField("Enter email address...", text: $email)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding(14)
                .background(Color(.systemGray6))
                .cornerRadius(10)
            
            Button(action: onSend) {
                HStack(spacing: 8) {
                    if isSending {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else if emailSent {
                        Image(systemName: "checkmark")
                            .fontWeight(.bold)
                        Text("INVITE SENT")
                            .font(.system(size: 14, weight: .bold))
                            .tracking(0.8)
                    } else {
                        Text("SEND INVITE")
                            .font(.system(size: 14, weight: .bold))
                            .tracking(0.8)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(emailSent ? Color.green : Color.black)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(email.isEmpty || isSending)
            .opacity(email.isEmpty ? 0.5 : 1.0)
        }
    }
}
