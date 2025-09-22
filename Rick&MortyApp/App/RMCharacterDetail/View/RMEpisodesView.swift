//
//  RMEpisodesView.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI

struct RMEpisodesBySeasonView: View {
    @Binding var episodes: [RMCharacterEpisodeModel]
    var toggleWatched: (RMCharacterEpisodeModel) -> Void
    
    private var seasons: [String: [RMCharacterEpisodeModel]] {
        Dictionary(grouping: episodes, by: { episode in
            let codePrefix = episode.code.prefix(3).uppercased()
            if let number = Int(codePrefix.suffix(2)) {
                return "Season \(number)"
            }
            return "Unknown Season"
        })
    }
    
    @State private var expandedSeasons: Set<String> = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                if episodes.isEmpty {
                    VStack(spacing: 16) {
                        Text("No episodes available offline")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Connect to the internet to download episodes")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(seasons.keys.sorted(), id: \.self) { season in
                            SeasonCardView(
                                season: season,
                                episodes: seasons[season] ?? [],
                                isExpanded: expandedSeasons.contains(season),
                                toggleExpanded: {
                                    if expandedSeasons.contains(season) {
                                        expandedSeasons.remove(season)
                                    } else {
                                        expandedSeasons.insert(season)
                                    }
                                },
                                toggleWatched: toggleWatched
                            )
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Episodes")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
struct SeasonCardView: View {
    let season: String
    let episodes: [RMCharacterEpisodeModel]
    let isExpanded: Bool
    let toggleExpanded: () -> Void
    let toggleWatched: (RMCharacterEpisodeModel) -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Button(action: toggleExpanded) {
                HStack {
                    Text(season)
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color("RMVioletColor"))
                .cornerRadius(12)
            }
            
            if isExpanded {
                VStack(spacing: 4) {
                    ForEach(episodes) { episode in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                let epNumber = Int(episode.code.suffix(2)) ?? 0
                                Text("Episode \(epNumber)")
                                    .font(.subheadline.bold())
                                    .foregroundColor(Color("RMOrangeColor"))
                                Text(episode.name)
                                    .font(.body)
                                    .foregroundColor(.primary)
                                Text("Air Date: \(episode.airDate)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button(action: {
                                toggleWatched(episode)
                            }) {
                                Image(systemName: episode.isWatched ? "eye.fill" : "eye")
                                    .foregroundColor(episode.isWatched ? .green : .gray)
                                    .padding(6)
                                    .background(episode.isWatched ? Color.green.opacity(0.2) : Color.gray.opacity(0.2))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(UIColor.systemBackground))
                                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                        )
                    }
                }
                .padding(.horizontal, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
                .animation(.easeInOut, value: isExpanded)
            }
        }
        .padding(.horizontal)
    }
}
