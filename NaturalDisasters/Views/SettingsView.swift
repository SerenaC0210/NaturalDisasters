//
//  SettingsView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI

struct SettingsView: View {
    // 4 settings
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("selectedLanguage") private var selectedLanguage = "en"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("refreshInterval") private var refreshInterval = 60 // in minutes
    
    @State private var showingFeedbackSheet = false
    @State private var feedbackText = ""
    @State private var showingAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Light/Dark Mode Toggle
                Section("Appearance") {
                    Toggle("Dark Mode", isOpen: $isDarkMode)
                        .onChange(of: isDarkMode) { _, newValue in
                            // Apply dark mode
                            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                                windowScene.windows.first?.overrideUserInterfaceStyle = newValue ? .dark : .light
                            }
                        }
                }
                
                // Section 2: Language Changer
                Section("Language") {
                    Picker("Language", selection: $selectedLanguage) {
                        Text("English").tag("en")
                        Text("Español").tag("es")
                        Text("Français").tag("fr")
                    }
                    .pickerStyle(.menu)
                }
                
                // Section 3: Notifications
                Section("Notifications") {
                    Toggle("Enable Notifications", isOpen: $notificationsEnabled)
                    
                    Picker("Refresh Interval", selection: $refreshInterval) {
                        Text("30 minutes").tag(30)
                        Text("1 hour").tag(60)
                        Text("2 hours").tag(120)
                        Text("Daily").tag(1440)
                    }
                    .disabled(!notificationsEnabled)
                }
                
                // Section 4: Feedback Form
                Section("Feedback") {
                    Button("Submit Feedback") {
                        showingFeedbackSheet = true
                    }
                }
                
                // Section 5: About (optional - links to InfoView)
                Section("About") {
                    NavigationLink("App Information") {
                        InfoView()
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingFeedbackSheet) {
                FeedbackSheet(feedbackText: $feedbackText, showingAlert: $showingAlert)
            }
            .alert("Thank You!", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your feedback has been submitted.")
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
