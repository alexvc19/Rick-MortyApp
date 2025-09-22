//
//  CharactersRepository.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

protocol FetchCharactersUseCase {
    func execute(page: Int, name: String?, status: String?, species: String?) async throws -> RMCharactersListModel
}

protocol CharactersRepository {
    func fetchCharacters(page: Int, name: String?, status: String?, species: String?) async throws -> RMCharactersListModel
}
