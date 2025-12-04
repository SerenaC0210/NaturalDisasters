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

// Separate view for disaster lists
struct DisasterListView: View {
    @State private var disasters: [DisasterEvent] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedEvent: DisasterEvent?
    @State private var showingDetail = false
    
    private let nasaService = NASAService()
    
    var currentDisasters: [DisasterEvent] {
        disasters.filter { $0.isOpen }
    }
    
    var pastDisasters: [DisasterEvent] {
        disasters.filter { !$0.isOpen }.sorted { event1, event2 in
            // Sort by most recent closure date
            guard let date1 = event1.closed, let date2 = event2.closed else {
                return false
            }
            return date1 > date2
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    ProgressView("Loading disasters...")
                } else if let error = errorMessage {
                    VStack {
                        Text("Error: \(error)")
                            .foregroundColor(.red)
                        Button("Retry") {
                            Task {
                                await loadDisasters()
                            }
                        }
                    }
                } else {
                    List {
                        // Current disasters section
                        Section("Current Disasters") {
                            if currentDisasters.isEmpty {
                                Text("No current disasters")
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(currentDisasters) { disaster in
                                    DisasterRowView(disaster: disaster)
                                        .onTapGesture {
                                            selectedEvent = disaster
                                            showingDetail = true
                                        }
                                }
                            }
                        }
                        
                        // Past disasters section
                        Section("Past Disasters") {
                            if pastDisasters.isEmpty {
                                Text("No past disasters")
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(pastDisasters) { disaster in
                                    DisasterRowView(disaster: disaster)
                                        .onTapGesture {
                                            selectedEvent = disaster
                                            showingDetail = true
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
            .sheet(isPresented: $showingDetail) {
                if let event = selectedEvent {
                    DetailView(event: event)
                }
            }
        }
    }
    
    private func loadDisasters() async {
        isLoading = true
        errorMessage = nil
        
        do {
            disasters = try await nasaService.fetchDisasters()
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
