//
//  Untitled.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation

final class RMFetchCharactersUseCaseImpl: FetchCharactersUseCase {
    private let repository: CharactersRepository
    
    init(repository: CharactersRepository) {
        self.repository = repository
    }
    
    func execute(page: Int, name: String?, status: String?, species: String?) async throws -> RMCharactersListModel {
        return try await repository.fetchCharacters(page: page, name: name, status: status, species: species)
    }
}
