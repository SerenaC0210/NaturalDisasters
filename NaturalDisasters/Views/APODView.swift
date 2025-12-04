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
    
    @State private var imageOpacity = 0.0
    
    private let nasaService = NASAService()
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    ProgressView(String(localized: "loading"))
                } else if let photo = apodPhoto {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Image
                            AsyncImage(url: URL(string: photo.url)) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(height: 300)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .opacity(imageOpacity)
                                        .onAppear {
                                            withAnimation(.easeIn(duration: 0.8)) {
                                                imageOpacity = 1.0 // fade in animation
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
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(String(localized: "error"))
                            .font(.headline)
                        Text(error)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Button(String(localized: "retry")) {
                            Task {
                                await loadAPOD()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle(String(localized: "apod_title"))
            .task {
                await loadAPOD()
            }
            .refreshable {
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
