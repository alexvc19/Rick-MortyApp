//
//  Untitled.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation

final class RMCharactersRepositoryManager: ClientHttpOutputProtocol {
    var httpClient: (any ClientHttpInputProtocol)?
    
    private let completion: (Result<RMCharactersListModel, Error>) -> Void
    
    init(completion: @escaping (Result<RMCharactersListModel, Error>) -> Void) {
        self.completion = completion
    }
    
    var bundle: String?
    
    func returnResponseSucessful(model: any Codable) {
        if let characters = model as? RMCharactersListModel {
            completion(.success(characters))
        } else {
            completion(.failure(NSError(domain: "Error on model", code: -1)))
        }
    }
    
    func returnResponseWithError(message: String) {
        completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: message])))
    }
}
