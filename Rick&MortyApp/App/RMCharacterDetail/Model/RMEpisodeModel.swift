//
//  RMEpisodeModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation

struct RMCharacterEpisodeModel: Identifiable, Codable {
    let id: Int
    let name: String
    let airDate: String
    let code: String
    let characters: [String]
    let url: String
    let created: String
    var isWatched: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case airDate = "air_date"
        case code = "episode"
        case characters
        case url
        case created
    }
    
    init(entity: EpisodeEntity) {
        self.id = Int(entity.id)
        self.name = entity.name ?? "Unknown"
        self.airDate = entity.airDate ?? ""
        self.code = entity.code ?? ""
        self.characters = entity.characters as? [String] ?? []
        self.url = entity.url ?? ""
        self.created = entity.created ?? ""
        self.isWatched = entity.isWatched
    }
    
}
