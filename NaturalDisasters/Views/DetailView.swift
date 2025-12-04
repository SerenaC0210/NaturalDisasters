//
//  DetailView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI
import MapKit

struct DisasterDetailView: View {
    let event: DisasterEvent
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Title
                    Text(event.title)
                        .font(.title)
                        .bold()
                    
                    // Status (Open or Closed)
                    HStack {
                        Text(event.closureStatus)
                            .font(.subheadline)
                            .bold()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(event.isOpen ? Color.red.opacity(0.2) : Color.green.opacity(0.2))
                            .foregroundColor(event.isOpen ? .red : .green)
                            .cornerRadius(8)
                        
                        Spacer()
                    }
                    
                    Divider()
                    
                    // ID
                    DetailRow(label: "ID", value: event.id)
                    
                    // Category
                    DetailRow(label: "Category", value: event.categoryName)
                    
                    // Description
                    if let description = event.description, !description.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                            Text(description)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    } else {
                        DetailRow(label: "Description", value: "No description available")
                    }
                    
                    Divider()
                    
                    // Sources
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sources")
                            .font(.headline)
                        
                        if event.sources.isEmpty {
                            Text("No sources available")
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
                    
                    // Closure Date (if closed)
                    if let closedDate = event.closed {
                        DetailRow(label: "Closed On", value: closedDate)
                    }
                    
                    // Location (if available)
                    if let firstGeometry = event.geometries.first {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Location")
                                .font(.headline)
                            Text("Date: \(firstGeometry.date)")
                                .font(.body)
                                .foregroundColor(.secondary)
                            Text("Coordinates: \(firstGeometry.coordinates[1], specifier: "%.4f"), \(firstGeometry.coordinates[0], specifier: "%.4f")")
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Disaster Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// Detail Rows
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
    DisasterDetailView(event: DisasterEvent(
        id: "EONET_123",
        title: "Wildfire - California",
        description: "A large wildfire burning in Northern California.",
        categories: [DisasterEvent.Category(id: "wildfires", title: "Wildfires")],
        sources: [DisasterEvent.Source(id: "NASA", url: "https://nasa.gov")],
        geometries: [DisasterEvent.Geometry(date: "2025-12-01", type: "Point", coordinates: [-122.4194, 37.7749])],
        closed: nil
    ))
}
