//
//  RMCharactersRepositoryImpl.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation

final class RMCharactersRepositoryImpl: CharactersRepository {
    private let client: ClientHttpInputProtocol
    
    init(client: ClientHttpInputProtocol) {
        self.client = client
    }
    
    func fetchCharacters(page: Int, name: String?, status: String?, species: String?) async throws -> RMCharactersListModel {
        let url = ConstansUrl.charactersURL(name: name, status: status, species: species, page: page)
        
        do {
            return try await client.get(url: url, model: RMCharactersListModel.self)
        } catch {
            if let nsError = error as NSError?, nsError.code == -1011 {
                return RMCharactersListModel(info: RMPaginatorModel(count: 0, pages: 1, next: "", prev: ""), results: [])
            }
            throw error
        }
    }
}
