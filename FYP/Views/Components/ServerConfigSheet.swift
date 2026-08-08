//
//  ServerConfigSheet.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 05/08/2026.
//

import SwiftUI

struct ServerConfigSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var serverIPText: String = ""
    @State private var showSavedAlert: Bool = false
    
    var onSave: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "gearshape.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    Text("Server Configuration")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            .padding(.top, 10)
            
            // Server URL / IP Input Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Server Base URL / IP")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                
                CustomTextField(
                    text: $serverIPText,
                    placeholder: "e.g. 192.168.0.107:8000",
                    icon: "network"
                )
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .keyboardType(.URL)
                
                // Helper hint text
                Text("To find your computer's IP on Mac, open Terminal and run: ipconfig getifaddr en0 (Wi-Fi) or ipconfig getifaddr en1 (Ethernet)")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            
            Spacer()
            
            // Save & Update Button
            CustomButton(placeholder: "Save & Update") {
                let formatted = NetworkManager.formatBaseURL(serverIPText)
                NetworkManager.baseURL = formatted
                serverIPText = formatted
                onSave?()
                dismiss()
            }
            .padding(.bottom, 10)
        }
        .padding(24)
        .onAppear {
            serverIPText = NetworkManager.baseURL
        }
    }
}
