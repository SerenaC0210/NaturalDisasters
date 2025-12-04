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
            // Tab 1 - EONET
            DisasterListsContent()
                .tabItem {
                    Label(String(localized: "disasters_tab"), systemImage: "exclamationmark.triangle")
                        .foregroundColor(.accentColor)
                }
            
            // Tab 2 - APOD
            APODView()
                .tabItem {
                    Label(String(localized: "apod_tab"), systemImage: "photo")
                        .foregroundColor(.custom)
                }
            
            // Tab 3 - Settings
            SettingsView()
                .tabItem {
                    Label(String(localized: "settings_tab"), systemImage: "gear")
                        .foregroundColor(.accentColor)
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
                    List {
                        Section(String(localized: "current_disasters")) {
                            if currentDisasters.isEmpty {
                                Text(String(localized: "no_current_disasters"))
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(Array(currentDisasters.enumerated()), id: \.element.id) { index, disaster in
                                    NavigationLink(destination: DetailView(event: disaster)) {
                                        DisasterRowView(disaster: disaster)
                                    }
                                    .transition(.scale.combined(with: .opacity))
                                }
                            }
                        }
                        
                        Section(String(localized: "past_disasters")) {
                            if pastDisasters.isEmpty {
                                Text(String(localized: "no_past_disasters"))
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(Array(pastDisasters.enumerated()), id: \.element.id) { index, disaster in
                                    NavigationLink(destination: DetailView(event: disaster)) {
                                        DisasterRowView(disaster: disaster)
                                    }
                                    .transition(.scale.combined(with: .opacity))
                                }
                            }
                        }
                    }
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: disasters)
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
            
            // debugging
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
                    Text(disaster.isOpen ? String(localized: "status_open") : String(localized: "status_closed"))
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(disaster.isOpen ? Color.red.opacity(0.2) : Color.green.opacity(0.2))
                        .foregroundColor(disaster.isOpen ? .red : .green)
                        .cornerRadius(8)
                }
                
                HStack {
                    Text("\(String(localized: "id_label")): \(disaster.id)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(disaster.categoryName)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
