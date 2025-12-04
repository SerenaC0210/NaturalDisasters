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
    
    @State private var showingFeedbackSheet = false
    @State private var feedbackText = ""
    @State private var showingAlert = false
    @State private var showingLanguageAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Light/Dark Mode Toggle
                Section(String(localized: "appearance_section")) {
                    Toggle(String(localized: "dark_mode"), isOn: $isDarkMode)
                        .onChange(of: isDarkMode) { _, newValue in
                            // Apply dark mode
                            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                                windowScene.windows.first?.overrideUserInterfaceStyle = newValue ? .dark : .light
                            }
                        }
                }
                
                // Section 2: Language Changer
                Section(String(localized: "language_section")) {
                    Picker(String(localized: "language"), selection: $selectedLanguage) {
                        Text("English").tag("en")
                        Text("Español").tag("es")
                        Text("Français").tag("fr")
                        Text("中文").tag("zh-Hans")
                        Text("日本語").tag("ja")
                    }
                    .pickerStyle(.menu)
                    .onChange(of: selectedLanguage) { oldValue, newValue in
                        // Save the language preference for next app launch
                        UserDefaults.standard.set([newValue], forKey: "AppleLanguages")
                        UserDefaults.standard.synchronize()
                        
                        // Show alert that app needs restart
                        showingLanguageAlert = true
                    }
                }
                
                // Section 3: Notifications
                Section(String(localized: "notifications_section")) {
                    Toggle(String(localized: "enable_notifications"), isOn: $notificationsEnabled)
                    
                    Picker(String(localized: "refresh_interval"), selection: $refreshInterval) {
                        Text(String(localized: "30_minutes")).tag(30)
                        Text(String(localized: "1_hour")).tag(60)
                        Text(String(localized: "2_hours")).tag(120)
                        Text(String(localized: "daily")).tag(1440)
                    }
                    .disabled(!notificationsEnabled)
                }
                
                // Section 4: Feedback Form
                Section(String(localized: "feedback_section")) {
                    Button(String(localized: "submit_feedback")) {
                        showingFeedbackSheet = true
                    }
                }
                
                // Section 5: About (optional - links to InfoView)
                Section(String(localized: "about_section")) {
                    NavigationLink(String(localized: "app_info")) {
                        InfoView()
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
            .alert(String(localized: "language"), isPresented: $showingLanguageAlert) {
                Button(String(localized: "ok"), role: .cancel) { }
            } message: {
                Text("Please restart the app for the language change to take effect.")
            }
        }
    }
}

// Feedback Sheet
struct FeedbackSheet: View {
    @Binding var feedbackText: String
    @Binding var showingAlert: Bool
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                TextEditor(text: $feedbackText)
                    .frame(minHeight: 200)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding()
                
                Spacer()
            }
            .navigationTitle(String(localized: "feedback_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "submit")) {
                        showingAlert = true
                        dismiss()
                        feedbackText = ""
                    }
                    .disabled(feedbackText.isEmpty)
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
