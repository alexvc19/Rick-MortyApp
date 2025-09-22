//
//  ContentView.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI
import Network

struct RMCharactersListView: View {
    @StateObject private var vm: RMCharactersListViewModel = {
        let container = AppDI.shared.container
        return container.resolve(RMCharactersListViewModel.self)!
    }()
    @State private var selectedCharacter: RMCharacterModel? = nil
    @State private var showDetail: Bool = false

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationView {
            VStack {
                filterPickers
                characterGrid
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Image("SplashLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 40)
                }
            }
            .searchable(text: $vm.searchText)
            .onChange(of: vm.searchText) { _ in
                Task { await vm.applyFilters() }
            }
            .onChange(of: vm.selectedStatus) { _ in
                Task { await vm.applyFilters() }
            }
            .onChange(of: vm.selectedSpecies) { _ in
                Task { await vm.applyFilters() }
            }
        }
    }
    private var filterPickers: some View {
        HStack {
            Spacer()
            Picker("Status", selection: $vm.selectedStatus) {
                ForEach(vm.statuses, id: \.self) { status in
                    Text(status).tag(status)
                }
            }
            .pickerStyle(MenuPickerStyle())

            Picker("Species", selection: $vm.selectedSpecies) {
                ForEach(vm.speciesList, id: \.self) { species in
                    Text(species).tag(species)
                }
            }
            .pickerStyle(MenuPickerStyle())
        }
        .padding(.horizontal)
    }
    private var characterGrid: some View {
        ScrollView {
            if vm.isLoading && vm.characters.isEmpty {
                ProgressView("Loading")
                    .padding()
            } else if vm.characters.isEmpty {
                VStack {
                    Text("No characters found")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.top, 40)
                    if !vm.searchText.isEmpty {
                        Text("Try a different search term or reset filters.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(vm.characters, id: \.id) { character in
                        CharacterCardView(
                            name: character.name ?? "",
                            imageURL: character.image ?? "",
                            species: character.species ?? "",
                            status: character.status ?? ""
                        )
                        .onTapGesture {
                            selectedCharacter = character
                            showDetail = true
                        }
                        .onAppear {
                            Task {
                                if await hasInternetConnection() {
                                    await vm.loadCharactersIfNeeded(currentCharacter: character)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .refreshable {
            await vm.refreshView()
        }
        .fullScreenCover(item: $selectedCharacter) { character in
            if let detailVM = AppDI.shared.container.resolve(RMCharacterDetailViewModel.self, argument: character) {
                NavigationStack {
                    RMCharacterDetailView(viewModel: detailVM)
                }
            }
        }
    }

    func hasInternetConnection() async -> Bool {
        await withCheckedContinuation { continuation in
            let monitor = NWPathMonitor()
            let queue = DispatchQueue(label: "InternetConnectionMonitor")

            monitor.pathUpdateHandler = { path in
                continuation.resume(returning: path.status == .satisfied)
                monitor.cancel()
            }

            monitor.start(queue: queue)
        }
    }
}
