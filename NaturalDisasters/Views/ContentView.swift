//
//  ContentView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            // Tab 1 - Lists
            DisasterListsContent()
                .tabItem {
                    Label("Disasters", systemImage: "exclamationmark.triangle")
                }
            
            // Tab 2 - APOD
            APODView()
                .tabItem {
                    Label("APOD", systemImage: "photo")
                }
            
            // Tab 3 - Settings
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
    
    // Event Details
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
        Array(disasters.filter { $0.isOpen }.prefix(5)) // Limit of 5
    }
    
    var pastDisasters: [DisasterEvent] {
        Array(disasters.filter { !$0.isOpen }
            .sorted { event1, event2 in
                guard let date1 = event1.closed, let date2 = event2.closed else {
                    return false
                }
                return date1 > date2
            }
            .prefix(8)) // Limit to 8 most recent
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    VStack {
                        ProgressView("Loading disasters...")
                        Text("This may take a moment...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                } else if let error = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text("Error Loading Data")
                            .font(.headline)
                        Text(error)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Button("Retry") {
                            Task {
                                await loadDisasters()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        Section("Current Disasters (Top 5)") {
                            if currentDisasters.isEmpty {
                                Text("No current disasters")
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(currentDisasters) { disaster in
                                    NavigationLink(destination: DetailView(event: disaster)) {
                                        DisasterRowView(disaster: disaster)
                                    }
                                }
                            }
                        }
                        
                        Section("Past Disasters (Most Recent 8)") {
                            if pastDisasters.isEmpty {
                                Text("No past disasters")
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(pastDisasters) { disaster in
                                    NavigationLink(destination: DetailView(event: disaster)) {
                                        DisasterRowView(disaster: disaster)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Disasters")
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
            
            // Debug: Check how many open vs closed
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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(disaster.title)
                    .font(.headline)
                Spacer()
                Text(disaster.closureStatus)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(disaster.isOpen ? Color.red.opacity(0.2) : Color.green.opacity(0.2))
                    .foregroundColor(disaster.isOpen ? .red : .green)
                    .cornerRadius(8)
            }
            
            HStack {
                Text("ID: \(disaster.id)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(disaster.categoryName)
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
