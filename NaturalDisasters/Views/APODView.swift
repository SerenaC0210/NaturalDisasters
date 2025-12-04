//
//  APODView.swift
//  NaturalDisasters
//
//  Created by Serena Chen on 12/4/25.
//

import SwiftUI

struct APODView: View {
    @State private var apodPhoto: APODPhoto?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var imageRotation = 0.0  // spin animation
    
    private let nasaService = NASAService()
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    ProgressView(String(localized: "loading"))
                } else if let photo = apodPhoto {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Click the Image!")
                                .font(.headline)
                                .foregroundColor(.blue)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.bottom, 8)
                            
                            // spin animation
                            AsyncImage(url: URL(string: photo.url)) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(height: 300)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .rotationEffect(.degrees(imageRotation))
                                        .onTapGesture {
                                            // Spin the image when tapped
                                            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                                                imageRotation += 360
                                            }
                                        }
                                case .failure:
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundColor(.gray)
                                        .frame(height: 300)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            
                            // Title
                            Text(photo.title)
                                .font(.title)
                                .bold()
                                .foregroundColor(.accent)
                            
                            // Date
                            Text(photo.date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            // Explanation
                            Text(photo.explanation)
                                .font(.body)
                            
                            // Copyright if available
                            if let copyright = photo.copyright {
                                Text("© \(copyright)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                    }
                } else if let error = errorMessage {
                    VStack {
                        Text("\(String(localized: "error")): \(error)")
                            .foregroundColor(.red)
                        Button(String(localized: "retry")) {
                            Task {
                                await loadAPOD()
                            }
                        }
                    }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(String(localized: "apod_title"))
                        .font(.headline)
                        .foregroundColor(.custom)
                }
            }
            .task {
                await loadAPOD()
            }
        }
    }
    
    private func loadAPOD() async {
        isLoading = true
        errorMessage = nil
        
        do {
            apodPhoto = try await nasaService.fetchAPOD()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}

#Preview {
    APODView()
}
