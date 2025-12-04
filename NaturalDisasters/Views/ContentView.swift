//
//  ContentView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0
    @AppStorage("apodNotificationEnabled") private var apodNotificationEnabled = true
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DisasterListsContent()
                .tabItem {
                    Label(String(localized: "disasters_tab"), systemImage: "exclamationmark.triangle")
                }
                .tag(0)
            
            APODView()
                .tabItem {
                    Label(String(localized: "apod_tab"), systemImage: "photo")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Label(String(localized: "settings_tab"), systemImage: "gear")
                }
                .tag(2)
        }
        .task {
            print("App launched, checking notification setting...")
            if apodNotificationEnabled {
                print("APOD notification is enabled, requesting permission...")
                let granted = await NotificationManager.shared.requestAuthorization()
                print("Permission granted: \(granted)")
                if granted {
                    print("Scheduling notification...")
                    NotificationManager.shared.scheduleWelcomeNotification()
                }
            } else {
                print("APOD notification is disabled in settings")
            }
        }
    }
    
    @ViewBuilder
    private func DisasterListsContent() -> some View {
        DisasterListView()
    }
}
struct DisasterListView: View {
    @State private var disasters: [DisasterEvent] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let nasaService = NASAService()
    
    var currentDisasters: [DisasterEvent] {
        Array(disasters.filter { $0.isOpen }.prefix(5))
    }
    
    var pastDisasters: [DisasterEvent] {
        Array(disasters.filter { !$0.isOpen }
            .sorted { event1, event2 in
                guard let date1 = event1.closed, let date2 = event2.closed else {
                    return false
                }
                return date1 > date2
            }
            .prefix(25))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    VStack {
                        ProgressView(String(localized: "loading_disasters"))
                        Text(String(localized: "may_take_moment"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                } else if let error = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(String(localized: "error_loading"))
                            .font(.headline)
                        Text(error)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Button(String(localized: "retry")) {
                            Task {
                                await loadDisasters()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                            // Current Disasters Section
                            Section {
                                if currentDisasters.isEmpty {
                                    Text(String(localized: "no_current_disasters"))
                                        .foregroundColor(.secondary)
                                        .padding()
                                } else {
                                    ForEach(currentDisasters) { disaster in
                                        NavigationLink(destination: DetailView(event: disaster)) {
                                            DisasterRowView(disaster: disaster)
                                                .padding(.horizontal)
                                                .padding(.vertical, 8)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .scrollTransition { content, phase in // row scrolling animation
                                            content
                                                .opacity(phase.isIdentity ? 1.0 : 0.0)
                                                .scaleEffect(phase.isIdentity ? 1.0 : 0.7)
                                                .blur(radius: phase.isIdentity ? 0 : 5)
                                                .rotationEffect(.degrees(phase.isIdentity ? 0 : -10))
                                                .offset(x: phase.isIdentity ? 0 : -100)
                                        }
                                        
                                        Divider()
                                            .padding(.leading, 60)
                                    }
                                }
                            } header: {
                                Text(String(localized: "current_disasters"))
                                    .font(.headline)
                                    .foregroundColor(.custom)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color(UIColor.systemBackground))
                            }
                            
                            // Past Disasters Section
                            Section {
                                if pastDisasters.isEmpty {
                                    Text(String(localized: "no_past_disasters"))
                                        .foregroundColor(.secondary)
                                        .padding()
                                } else {
                                    ForEach(pastDisasters) { disaster in
                                        NavigationLink(destination: DetailView(event: disaster)) {
                                            DisasterRowView(disaster: disaster)
                                                .padding(.horizontal)
                                                .padding(.vertical, 8)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .scrollTransition { content, phase in // row scrolling animation
                                            content
                                                .opacity(phase.isIdentity ? 1.0 : 0.0)
                                                .scaleEffect(phase.isIdentity ? 1.0 : 0.7)
                                                .blur(radius: phase.isIdentity ? 0 : 5)
                                                .rotationEffect(.degrees(phase.isIdentity ? 0 : -10))
                                                .offset(x: phase.isIdentity ? 0 : -100)
                                        }
                                        
                                        Divider()
                                            .padding(.leading, 60)
                                    }
                                }
                            } header: {
                                Text(String(localized: "past_disasters"))
                                    .font(.headline)
                                    .foregroundColor(.accentColor)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color(UIColor.systemBackground))
                            }
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "disasters_title"))
            .task {
                await loadDisasters()
            }
            .refreshable {
                await loadDisasters()
            }
        }
    }
    
    private func loadDisasters() async {
        isLoading = true
        errorMessage = nil
        
        do {
            disasters = try await nasaService.fetchDisasters()
            
            let openCount = disasters.filter { $0.isOpen }.count
            let closedCount = disasters.filter { !$0.isOpen }.count
            print("Open disasters: \(openCount)")
            print("Closed disasters: \(closedCount)")
            print("Total disasters: \(disasters.count)")
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
// Row view for each disaster item
struct DisasterRowView: View {
    let disaster: DisasterEvent
    
    // pulse animation
    @State private var statusPulse = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Disaster icon
            Image(systemName: disaster.categoryIcon)
                .font(.title2)
                .foregroundColor(disaster.categoryColor)
                .frame(width: 40, height: 40)
                .background(disaster.categoryColor.opacity(0.2))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(disaster.title)
                        .font(.headline)
                    Spacer()
                    Text(disaster.closureStatus)
                        .font(.caption)
                        .bold()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(disaster.isOpen ? Color.red.opacity(statusPulse ? 0.8 : 0.3) : Color.green.opacity(0.2))
                        .foregroundColor(disaster.isOpen ? .red : .green)
                        .cornerRadius(8)
                        .scaleEffect(disaster.isOpen && statusPulse ? 1.15 : 1.0)
                        .shadow(color: disaster.isOpen ? .red.opacity(statusPulse ? 0.6 : 0) : .clear, radius: statusPulse ? 8 : 0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: statusPulse) // pulse animation
                        .onAppear {
                            if disaster.isOpen {
                                statusPulse = true
                            }
                        }
                }
                
                HStack {
                    Text("ID: \(disaster.id)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(disaster.categoryName)
                        .font(.caption)
                        .foregroundColor(disaster.categoryColor)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
#Preview {
    ContentView()
}
