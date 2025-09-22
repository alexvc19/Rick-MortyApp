//
//  CharacterModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

struct RMCharacterModel: Identifiable, Codable{
    let id: Int
    let name: String?
    let status: String?
    let species: String?
    let type: String?
    let gender: String?
    let origin: RMOriginModel?
    let location: RMCharacterLocationModel?
    let image: String?
    let episode: [String]?
    let url: String?
    let created: String?
    let isFavorite: Bool?
    
    enum CodingKeys: CodingKey {
        case id
        case name
        case status
        case species
        case type
        case gender
        case origin
        case location
        case image
        case episode
        case url
        case created
        case isFavorite
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(Int.self, forKey: .id) ?? 1
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.status = try container.decodeIfPresent(String.self, forKey: .status)
        self.species = try container.decodeIfPresent(String.self, forKey: .species)
        self.type = try container.decodeIfPresent(String.self, forKey: .type)
        self.gender = try container.decodeIfPresent(String.self, forKey: .gender)
        self.origin = try container.decodeIfPresent(RMOriginModel.self, forKey: .origin)
        self.location = try container.decodeIfPresent(RMCharacterLocationModel.self, forKey: .location)
        self.image = try container.decodeIfPresent(String.self, forKey: .image)
        self.episode = try container.decodeIfPresent([String].self, forKey: .episode)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
        self.created = try container.decodeIfPresent(String.self, forKey: .created)
        self.isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite)
    }
    
    init(entity: CharacterEntity) {
        self.id = Int(entity.id)
        self.name = entity.name
        self.status = entity.status
        self.species = entity.species
        self.type = entity.type
        self.gender = entity.gender
        self.origin = RMOriginModel(name: entity.origin ?? "", url: "")
        self.location = RMCharacterLocationModel(name: entity.location ?? "", url: "")
        self.image = entity.image
        self.episode = entity.episode as? [String]
        self.url = entity.url
        self.created = entity.created
        self.isFavorite = entity.isFavorite
    }
}
