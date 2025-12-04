//
//  InfoView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI

struct InfoView: View {
    // Retrieve app information from Bundle
    private var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Unknown"
    }
    
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"
    }
    
    private var buildNumber: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown"
    }
    
    private var copyright: String {
        Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String ?? "© 2025 All Rights Reserved"
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Image("AppIconDisplay")
                .resizable()
                .frame(width: 120, height: 120)
                .cornerRadius(20)
                .shadow(radius: 5)
            
            // App Name
            Text(appName)
                .font(.title)
                .bold()
            
            // Version and Build Number
            VStack(spacing: 8) {
                HStack {
                    Text(String(localized: "version"))
                        .foregroundColor(.secondary)
                    Text(appVersion)
                        .bold()
                }
                
                HStack {
                    Text(String(localized: "build"))
                        .foregroundColor(.secondary)
                    Text(buildNumber)
                        .bold()
                }
            }
            .font(.subheadline)
            
            Divider()
                .padding(.horizontal, 40)
            
            // Copyright
            Text(copyright)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
        }
        .padding(.top, 40)
        .navigationTitle(String(localized: "about_title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        InfoView()
    }
}
