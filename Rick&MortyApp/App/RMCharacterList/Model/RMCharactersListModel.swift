//
//  CharacterListModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//
import Foundation

struct RMCharactersListModel: Codable {
    let info: RMPaginatorModel
    let results: [RMCharacterModel]
    
    init(info: RMPaginatorModel, results: [RMCharacterModel]) {
        self.info = info
        self.results = results
    }
    
    enum CodingKeys: CodingKey {
        case info
        case results
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.info = try container.decode(RMPaginatorModel.self, forKey: .info)
        self.results = try container.decode([RMCharacterModel].self, forKey: .results)
    }
}
