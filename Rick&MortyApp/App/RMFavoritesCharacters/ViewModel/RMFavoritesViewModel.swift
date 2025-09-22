//
//  RMFavoritesViewModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 21/09/25.
//

import Combine
import CoreData

final class RMFavoritesViewModel: ObservableObject {
    @Published var favoriteCharacters: [RMCharacterModel] = []

    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        fetchFavorites()
    }

    func fetchFavorites() {
        let request: NSFetchRequest<CharacterEntity> = CharacterEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isFavorite == YES")

        do {
            let entities = try context.fetch(request)
            self.favoriteCharacters = entities.map { RMCharacterModel(entity: $0) }
        } catch {
            print("Error fetching favorites: \(error)")
            self.favoriteCharacters = []
        }
    }

    func refresh() {
        fetchFavorites()
    }
}
