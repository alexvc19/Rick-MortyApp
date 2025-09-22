//
//  RMCharacterDetalView.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI
import MapKit

struct RMCharacterDetailView: View {
    @StateObject private var vm: RMCharacterDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showMap = false
    @State private var showEpisodes = false

    init(viewModel: RMCharacterDetailViewModel) {
        _vm = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                characterHeader
                actionButtons
                mapButton
            }
            .padding(.vertical)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Close") {
                    dismiss()
                }
            }
        }
        .navigationTitle(vm.character.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEpisodes) {
            RMEpisodesBySeasonView(
                    episodes: $vm.episodes,
                    toggleWatched: { episode in
                        vm.toggleEpisodeWatched(episode)
                    }
                )
        }
    }

    private var characterHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.3), Color.green.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5)
                
                AsyncImage(url: URL(string: vm.character.image ?? "")) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 200, height: 200)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 4)
                            )
                            .shadow(radius: 5)
                    case .failure:
                        Image(systemName: "person.crop.circle.badge.exclam")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .padding()
                    @unknown default: EmptyView()
                    }
                }
            }
            .frame(height: 220)
            Text(vm.character.name ?? "Unknown")
                .font(.title.bold())
                .foregroundColor(.primary)
            
            HStack(spacing: 12) {
                if let gender = vm.character.gender {
                    InfoBadge(title: gender, color: .purple)
                }
                if let species = vm.character.species {
                    InfoBadge(title: species, color: .orange)
                }
                if let status = vm.character.status {
                    InfoBadge(title: status, color: statusColor(status))
                }
                if let location = vm.character.location?.name {
                    InfoBadge(title: location, color: .blue, icon: "mappin.circle.fill")
                }
            }
        }
        .padding(.horizontal)
    }

    struct InfoBadge: View {
        let title: String
        let color: Color
        var icon: String? = nil
        
        var body: some View {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption.bold())
                }
                Text(title)
                    .font(.caption.bold())
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 12)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .clipShape(Capsule())
        }
    }

    private var favoriteButton: some View {
        Button(action: { vm.toggleFavorite() }) {
            HStack {
                Image(systemName: vm.isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(vm.isFavorite ? .red : .gray)
                Text("Favorito")
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal)
    }
    
    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button(action: { vm.toggleFavorite() }) {
                HStack {
                    Image(systemName: vm.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(vm.isFavorite ? .red : .gray)
                    Text("Favorito")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Button(action: { showEpisodes = true }) {
                HStack {
                    Image(systemName: "tv")
                        .foregroundColor(Color("RMVioletColor"))
                    Text("Episodios")
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal)
    }

    private var mapButton: some View {
        Button(action: { showMap = true }) {
            Text("View on Map")
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal)
        .fullScreenCover(isPresented: $showMap) {
            RMCharacterMapView(coordinate: vm.lastLocationCoordinate)
        }
    }

    private func statusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "alive": return .green
        case "dead": return .red
        default: return .gray
        }
    }
}
