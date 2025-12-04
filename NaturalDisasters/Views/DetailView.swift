//
//  DetailView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI
import MapKit

struct DetailView: View {
    let event: DisasterEvent
    @State private var statusPulse = false // animation
    @State private var showingShareSheet = false // action sheet
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Map
                if let firstGeometry = event.geometries.first,
                   firstGeometry.coordinates.count >= 2 {
                    Map(position: .constant(mapPosition)) {
                        Annotation(event.title, coordinate: CLLocationCoordinate2D(
                            latitude: firstGeometry.coordinates[1],
                            longitude: firstGeometry.coordinates[0]
                        )) {
                            ZStack {
                                Circle()
                                    .fill(event.categoryColor)
                                    .frame(width: 40, height: 40)
                                    .shadow(radius: 3)
                                
                                Image(systemName: event.categoryIcon)
                                    .foregroundColor(.white)
                                    .font(.title3)
                            }
                        }
                    }
                    .frame(height: 250)
                    .cornerRadius(12)
                }
                // Title
                Text(event.title)
                    .font(.title)
                    .bold()
                
                // Status
                HStack {
                    Text(event.isOpen ? String(localized: "status_open") : String(localized: "status_closed"))
                        .font(.subheadline)
                        .bold()
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(event.isOpen ? Color.red.opacity(statusPulse ? 0.8 : 0.3) : Color.green.opacity(0.2))
                        .foregroundColor(event.isOpen ? .red : .green)
                        .cornerRadius(8)
                        .scaleEffect(event.isOpen && statusPulse ? 1.15 : 1.0)
                        .shadow(color: event.isOpen ? .red.opacity(statusPulse ? 0.6 : 0) : .clear, radius: statusPulse ? 8 : 0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: statusPulse) // pulse animation
                        .onAppear {
                            if event.isOpen {
                                statusPulse = true
                            }
                        }
                    
                    Spacer()
                }
                
                Divider()
                
                // ID
                DetailRow(label: String(localized: "id_label"), value: event.id)
                
                // Category
                DetailRow(label: String(localized: "category_label"), value: event.categoryName)
                
                // Description
                if let description = event.description, !description.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(String(localized: "description_label"))
                            .font(.headline)
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                } else {
                    DetailRow(label: String(localized: "description_label"), value: String(localized: "no_description"))
                }
                
                Divider()
                
                // Sources
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(localized: "sources_label"))
                        .font(.headline)
                    
                    if event.sources.isEmpty {
                        Text(String(localized: "no_sources"))
                            .foregroundColor(.secondary)
                            .font(.body)
                    } else {
                        ForEach(event.sources, id: \.id) { source in
                            Link(destination: URL(string: source.url)!) {
                                HStack {
                                    Image(systemName: "link")
                                    Text(source.id)
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                }
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Closure Date
                if let closedDate = event.closed {
                    DetailRow(label: String(localized: "closed_on"), value: closedDate)
                }
                
                // Location
                if let firstGeometry = event.geometries.first {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(String(localized: "location_details"))
                            .font(.headline)
                        Text("\(String(localized: "date_label")): \(firstGeometry.date)")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        // Coordinates
                        if firstGeometry.coordinates.count >= 2 {
                            Text("\(String(localized: "coordinates_label")): \(firstGeometry.coordinates[1], specifier: "%.4f"), \(firstGeometry.coordinates[0], specifier: "%.4f")")
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(String(localized: "details_title"))
        .navigationBarTitleDisplayMode(.inline)
        
        // toolbar for actions
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .confirmationDialog("Share Disaster Info", isPresented: $showingShareSheet) {
            Button("Copy Title") {
                UIPasteboard.general.string = event.title
            }
            Button("Copy ID") {
                UIPasteboard.general.string = event.id
            }
            Button("Copy Coordinates") {
                if let geo = event.geometries.first, geo.coordinates.count >= 2 {
                    UIPasteboard.general.string = "\(geo.coordinates[1]), \(geo.coordinates[0])"
                }
            }
            Button("Open in Maps") {
                if let geo = event.geometries.first, geo.coordinates.count >= 2 {
                    let url = URL(string: "maps://?ll=\(geo.coordinates[1]),\(geo.coordinates[0])")!
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose an action")
        }
    }
    
    // Create a map position from the first geometry coordinates
    private var mapPosition: MapCameraPosition {
        if let firstGeometry = event.geometries.first,
           firstGeometry.coordinates.count >= 2 {
            let coordinate = CLLocationCoordinate2D(
                latitude: firstGeometry.coordinates[1],
                longitude: firstGeometry.coordinates[0]
            )
            return .region(MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
            ))
        }
        return .automatic
    }
}

// Helper view for detail rows
struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.headline)
            Text(value)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        DetailView(event: DisasterEvent(
            id: "EONET_123",
            title: "Wildfire - California",
            description: "A large wildfire burning in Northern California.",
            link: nil,
            categories: [DisasterEvent.Category(id: 123, title: "Wildfires")],
            sources: [DisasterEvent.Source(id: "NASA", url: "https://nasa.gov")],
            geometries: [DisasterEvent.Geometry(date: "2025-12-01", type: "Point", coordinates: [-122.4194, 37.7749])],
            closed: nil
        ))
    }
}
