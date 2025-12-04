//
//  SettingsView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI

struct SettingsView: View {
    // 4 settings
    @AppStorage("isDarkMode") private var isDarkMode = true
    @AppStorage("selectedLanguage") private var selectedLanguage = "en"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("refreshInterval") private var refreshInterval = 60 // in minutes
    @AppStorage("apodNotificationEnabled") private var apodNotificationEnabled = true
    
    @State private var showingFeedbackSheet = false
    @State private var feedbackText = ""
    @State private var showingAlert = false
    @State private var showingLanguageAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                
                // About
                Section(String(localized: "about_section")) {
                    NavigationLink(String(localized: "app_info")) {
                        InfoView()
                    }
                }
                
                // Light/Dark Mode Toggle
                Section(String(localized: "appearance_section")) {
                    Toggle(String(localized: "dark_mode"), isOn: $isDarkMode)
                        .onChange(of: isDarkMode) { _, newValue in
                            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                                windowScene.windows.first?.overrideUserInterfaceStyle = newValue ? .dark : .light
                            }
                        }
                }
                
                // Language Changer
                Section(String(localized: "language_section")) {
                    Picker(String(localized: "language"), selection: $selectedLanguage) {
                        Text("English").tag("en")
                        Text("Español").tag("es")
                        Text("Français").tag("fr")
                    }
                    .pickerStyle(.menu)
                    .onChange(of: selectedLanguage) { oldValue, newValue in
                        UserDefaults.standard.set([newValue], forKey: "AppleLanguages")
                        UserDefaults.standard.synchronize()
                        
                        // Show alert that app needs restart
                        showingLanguageAlert = true
                    }
                }
                
                // Notifications
                Section(String(localized: "notifications_section")) {
                    Toggle(String(localized: "enable_notifications"), isOn: $notificationsEnabled)
                    
                    Toggle("APOD Notification", isOn: $apodNotificationEnabled)
                        .disabled(!notificationsEnabled)
                    
                    Picker(String(localized: "refresh_interval"), selection: $refreshInterval) {
                        Text(String(localized: "30_minutes")).tag(30)
                        Text(String(localized: "1_hour")).tag(60)
                        Text(String(localized: "2_hours")).tag(120)
                        Text(String(localized: "daily")).tag(1440)
                    }
                    .disabled(!notificationsEnabled)
                }
                
                // Feedback Form
                Section(String(localized: "feedback_section")) {
                    Button(String(localized: "submit_feedback")) {
                        showingFeedbackSheet = true
                    }
                }
            }
            .navigationTitle(String(localized: "settings_title"))
            .sheet(isPresented: $showingFeedbackSheet) {
                FeedbackSheet(feedbackText: $feedbackText, showingAlert: $showingAlert)
            }
            .alert(String(localized: "thank_you"), isPresented: $showingAlert) {
                Button(String(localized: "ok"), role: .cancel) { }
            } message: {
                Text(String(localized: "feedback_submitted"))
            }
            .alert(String(localized: "language"), isPresented: $showingLanguageAlert) { // Alert to restart the app (this is to fulfill the Alert requirement)
                Button(String(localized: "ok"), role: .cancel) { }
            } message: {
                Text(String(localized: "Please restart the app for the language change to take effect."))
            }
        }
    }
}

// Feedback Sheet
struct FeedbackSheet: View {
    @Binding var feedbackText: String
    @Binding var showingAlert: Bool
    @Environment(\.dismiss) private var dismiss
    
    @State private var feedbackTitle = ""
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                // Title
                VStack(alignment: .leading, spacing: 8) {
                    Text("Subject")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    TextField("Subject Title", text: $feedbackTitle)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                }
                
                // Feedback text editor
                VStack(alignment: .leading, spacing: 8) {
                    Text("Feedback")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    ZStack(alignment: .topLeading) {
                        // Placeholder text
                        if feedbackText.isEmpty {
                            Text("Enter feedback here...")
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                        }
                        
                        TextEditor(text: $feedbackText)
                            .frame(minHeight: 200)
                            .scrollContentBackground(.hidden)
                            .cornerRadius(8)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding(.top, 20)
            .navigationTitle("Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") {
                        showingAlert = true
                        dismiss()
                        feedbackText = ""
                        feedbackTitle = ""
                    }
                    .disabled(feedbackText.isEmpty || feedbackTitle.isEmpty)
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
