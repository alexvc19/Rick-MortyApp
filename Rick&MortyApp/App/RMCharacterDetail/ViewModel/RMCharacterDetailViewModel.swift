//
//  RMCharacterDetailViewModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation
import CoreLocation
import SwiftUICore
import CoreData

final class RMCharacterDetailViewModel: ObservableObject {
    @Published var character: RMCharacterModel
    @Published var episodes: [RMCharacterEpisodeModel] = []
    @Published var isFavorite: Bool = false
    @Published var isOfflineMessageVisible: Bool = false
    @Published var isLoading: Bool = true

    private let fetchEpisodesUseCase: FetchEpisodesUseCase
    private let context: NSManagedObjectContext

    var lastLocationCoordinate: CLLocationCoordinate2D {
        let latitude = Double.random(in: 14.5...32.7)
        let longitude = Double.random(in: -118.5...(-86.5))
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(character: RMCharacterModel,
         fetchEpisodesUseCase: FetchEpisodesUseCase,
         context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.character = character
        self.fetchEpisodesUseCase = fetchEpisodesUseCase
        self.context = context
        loadFavoriteState()
        Task { await loadEpisodes() }
    }

    @MainActor
    func loadEpisodes() async {
        isLoading = true
        defer { isLoading = false }
        var localEpisodes = fetchLocalEpisodes(for: character)
        if localEpisodes.isEmpty && !(character.episode?.isEmpty ?? true) {
            let ids = character.episode?.compactMap { URL(string: $0)?.lastPathComponent } ?? []
            do {
                let apiEpisodes = try await fetchEpisodesUseCase.execute(from: ids)
                saveEpisodesToCoreData(apiEpisodes, for: character)
                localEpisodes = apiEpisodes
            } catch {
                print("Error cargando episodios: \(error)")
                self.isOfflineMessageVisible = true
                return
            }
        }
        
        let watchedEpisodes = fetchWatchedEpisodes(for: character)
        
        localEpisodes = localEpisodes.map { episode in
            var ep = episode
            ep.isWatched = watchedEpisodes.contains(where: { $0.id == episode.id && $0.isWatched })
            return ep
        }
        
        self.episodes = localEpisodes
        self.isOfflineMessageVisible = false
    }

    func toggleEpisodeWatched(_ episode: RMCharacterEpisodeModel) {
        guard let index = episodes.firstIndex(where: { $0.id == episode.id }) else { return }
        
        episodes[index].isWatched.toggle()
        let isWatched = episodes[index].isWatched
        
        let request: NSFetchRequest<EpisodeEntity> = EpisodeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", episode.id)
        
        do {
            let results = try context.fetch(request)
            let entity: EpisodeEntity
            
            if let existing = results.first {
                entity = existing
            } else {
                entity = EpisodeEntity(context: context)
                entity.id = Int64(episode.id)
                entity.name = episode.name
                entity.code = episode.code
                entity.airDate = episode.airDate
                
                let characterIds = episode.characters.compactMap { URL(string: $0)?.lastPathComponent }
                entity.characters = characterIds.joined(separator: ",") as NSObject
            }
            
            entity.isWatched = isWatched
            try context.save()
            
            print("Episode \(episode.name) marked as watched: \(isWatched)")
        } catch {
            print("Error guardando episodio visto: \(error)")
        }
    }
    
    private func fetchLocalEpisodes(for character: RMCharacterModel) -> [RMCharacterEpisodeModel] {
        let request: NSFetchRequest<EpisodeEntity> = EpisodeEntity.fetchRequest()
        
        do {
            let results = try context.fetch(request)
            return results.compactMap { entity in
                guard let charactersString = entity.characters as? String else { return nil }
                let characterIds = charactersString.split(separator: ",").map(String.init)
                if characterIds.contains(String(character.id)) {
                    return RMCharacterEpisodeModel(entity: entity)
                }
                return nil
            }
        } catch {
            print("Error fetch local episodes: \(error)")
            return []
        }
    }

    private func fetchWatchedEpisodes(for character: RMCharacterModel) -> [RMCharacterEpisodeModel] {
        let request: NSFetchRequest<EpisodeEntity> = EpisodeEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isWatched == YES")
        
        do {
            let results = try context.fetch(request)
            return results.compactMap { entity in
                guard let charactersString = entity.characters as? String else { return nil }
                let characterIds = charactersString.split(separator: ",").map(String.init)
                if characterIds.contains(String(character.id)) {
                    return RMCharacterEpisodeModel(entity: entity)
                }
                return nil
            }
        } catch {
            print("Error fetch watched episodes: \(error)")
            return []
        }
    }
    private func saveEpisodesToCoreData(_ episodes: [RMCharacterEpisodeModel], for character: RMCharacterModel) {
        for episode in episodes {
            let request: NSFetchRequest<EpisodeEntity> = EpisodeEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d", episode.id)
            
            do {
                let results = try context.fetch(request)
                let entity: EpisodeEntity
                
                if let existing = results.first {
                    entity = existing
                } else {
                    entity = EpisodeEntity(context: context)
                    entity.id = Int64(episode.id)
                    entity.name = episode.name
                    entity.code = episode.code
                    entity.airDate = episode.airDate
                    entity.isWatched = episode.isWatched
                }
                var characterIds: [String] = []
                if let existingCharacters = entity.characters as? String {
                    characterIds = existingCharacters.split(separator: ",").map(String.init)
                }
                
                let characterId = String(character.id)
                if !characterIds.contains(characterId) {
                    characterIds.append(characterId)
                    entity.characters = characterIds.joined(separator: ",") as NSObject
                }
                
            } catch {
                print("Error checking existing episode: \(error)")
                continue
            }
        }
        
        do {
            try context.save()
        } catch {
            print("Error guardando episodios: \(error)")
        }
    }

    func toggleFavorite() {
        isFavorite.toggle()
        let request: NSFetchRequest<CharacterEntity> = CharacterEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", character.id)
        
        if let entity = try? context.fetch(request).first {
            entity.isFavorite = isFavorite
        } else {
            let entity = CharacterEntity(context: context)
            entity.id = Int64(character.id)
            entity.name = character.name
            entity.image = character.image
            entity.isFavorite = isFavorite
        }
        do {
            try context.save()
            print("Favorito actualizado en CoreData: \(isFavorite)")
        } catch {
            print("Error guardando favorito: \(error)")
        }
    }
    
    private func loadFavoriteState() {
        let request: NSFetchRequest<CharacterEntity> = CharacterEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", character.id)
        
        if let entity = try? context.fetch(request).first {
            self.isFavorite = entity.isFavorite
        } else {
            self.isFavorite = false
        }
    }
    
    
}
