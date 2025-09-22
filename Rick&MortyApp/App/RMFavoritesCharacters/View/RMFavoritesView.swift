//
//  RMFavoritesView.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI
import LocalAuthentication
struct RMFavoritesView: View {
    @StateObject private var vm = RMFavoritesViewModel()
    @State private var selectedCharacter: RMCharacterModel? = nil
    
    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ScrollView {
            if vm.favoriteCharacters.isEmpty {
                VStack {
                    Image(systemName: "heart.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                        .padding(.bottom, 8)

                    Text("No favorites yet")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(vm.favoriteCharacters, id: \.id) { character in
                        CharacterCardView(
                            name: character.name ?? "",
                            imageURL: character.image ?? "",
                            species: character.species ?? "",
                            status: character.status ?? ""
                        )
                        .onTapGesture {
                            selectedCharacter = character
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Favorites")
        .onAppear {
            vm.refresh()
        }
        .fullScreenCover(item: $selectedCharacter) { character in
            if let detailVM = AppDI.shared.container.resolve(RMCharacterDetailViewModel.self, argument: character) {
                NavigationStack {
                    RMCharacterDetailView(viewModel: detailVM)
                        .onDisappear {
                            vm.refresh()
                        }
                }
            }
        }
    }
}
