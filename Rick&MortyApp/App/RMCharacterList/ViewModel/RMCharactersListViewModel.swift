//
//  RMCharactersListViewModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation
import SwiftUI
import CoreData

final class RMCharactersListViewModel: ObservableObject {
    @Published var characters: [RMCharacterModel] = []
    @Published var isLoading: Bool = false
    @Published var speciesList: [String] = ["All"]
    @Published var selectedSpecies: String = "All"
    @Published var selectedStatus: String = "All"
    @Published var searchText: String = ""

    private let fetchCharactersUseCase: FetchCharactersUseCase
    private let context: NSManagedObjectContext

    private var currentPage = 1
    private var totalPages = 1

    let statuses = ["All", "Alive", "Dead", "Unknown"]

    init(fetchCharactersUseCase: FetchCharactersUseCase,
         context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.fetchCharactersUseCase = fetchCharactersUseCase
        self.context = context
        Task { await initializeData() }
    }

    @MainActor
    private func initializeData() async {
        isLoading = true
        await loadAllSpecies()
        
        let localCharacters = fetchLocalCharacters()
        
        if !localCharacters.isEmpty {
            self.characters = localCharacters
        }
        
        currentPage = 1
        totalPages = 999
        
        await loadNextPage()
        isLoading = false
    }

    private func loadAllSpecies() async {
        var page = 1
        var totalPagesTemp = 1
        var speciesSet = Set<String>()

        repeat {
            do {
                let response = try await fetchCharactersUseCase.execute(
                    page: page,
                    name: nil,
                    status: nil,
                    species: nil
                )
                response.results.forEach { char in
                    if let species = char.species, !species.isEmpty {
                        speciesSet.insert(species)
                    }
                }
                totalPagesTemp = response.info.pages ?? 1
                page += 1
            } catch {
                break
            }
        } while page <= totalPagesTemp

        let sortedSpecies = speciesSet.sorted()
        await MainActor.run {
            self.speciesList.append(contentsOf: sortedSpecies)
        }
    }

    @MainActor
    func loadCharactersIfNeeded(currentCharacter: RMCharacterModel?) async {
        guard !isLoading else { return }
        guard let current = currentCharacter else { return }

        let thresholdIndex = characters.index(characters.endIndex, offsetBy: -5)
        if let currentIndex = characters.firstIndex(where: { $0.id == current.id }),
           currentIndex >= thresholdIndex,
           currentPage <= totalPages {
            await loadNextPage()
        }
    }

    @MainActor
    private func loadNextPage() async {
        guard currentPage <= totalPages else { return }
        isLoading = true
        
        defer { isLoading = false }

        do {
            let response = try await fetchCharactersUseCase.execute(
                page: currentPage,
                name: searchText.isEmpty ? nil : searchText,
                status: selectedStatus == "All" ? nil : selectedStatus.lowercased(),
                species: selectedSpecies == "All" ? nil : selectedSpecies
            )
            
            let newCharacters = response.results.filter { newChar in
                !characters.contains(where: { $0.id == newChar.id })
            }
            
            characters.append(contentsOf: newCharacters)
            saveCharactersToCoreData(newCharacters)
            
            totalPages = response.info.pages ?? 1
            currentPage += 1
        } catch {
            print("Error cargando personajes: \(error)")
            // Fallback: mostrar mensaje offline o usar Core Data
        }
    }


    @MainActor
    func applyFilters() async {
        let filteredCharacters = fetchLocalCharacters(
            name: searchText,
            species: selectedSpecies,
            status: selectedStatus
        )
        self.characters = filteredCharacters
        
        currentPage = 1
        totalPages = 999
        await loadNextPage()
    }
    
    @MainActor
    func refreshView() async {
        searchText = ""
        selectedSpecies = "All"
        selectedStatus = "All"
        
        self.characters = fetchLocalCharacters()
        
        currentPage = 1
        totalPages = 999
        await loadNextPage()
    }

    private func saveCharactersToCoreData(_ characters: [RMCharacterModel]) {
        for character in characters {
            if fetchLocalCharacters().contains(where: { $0.id == character.id }) { continue }

            let entity = CharacterEntity(context: context)
            entity.id = Int64(character.id)
            entity.name = character.name
            entity.species = character.species
            entity.status = character.status
            entity.origin = character.origin?.name
            entity.location = character.location?.name
            entity.image = character.image
            entity.episode = character.episode as NSObject?
            entity.url = character.url
            entity.created = character.created
        }

        do {
            try context.save()
        } catch {
            print(error)
        }
    }

    private func fetchLocalCharacters(name: String = "", species: String = "All", status: String = "All") -> [RMCharacterModel] {
        let request: NSFetchRequest<CharacterEntity> = CharacterEntity.fetchRequest()
        var predicates: [NSPredicate] = []

        if !name.isEmpty {
            predicates.append(NSPredicate(format: "name CONTAINS[cd] %@", name))
        }
        if species != "All" {
            predicates.append(NSPredicate(format: "species ==[cd] %@", species))
        }
        if status != "All" {
            predicates.append(NSPredicate(format: "status ==[cd] %@", status))
        }

        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }

        do {
            let results = try context.fetch(request)
            return results.map { RMCharacterModel(entity: $0) }
        } catch {
            return []
        }
    }
}
