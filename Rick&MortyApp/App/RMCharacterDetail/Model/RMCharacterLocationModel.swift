//
//  RMCharacterLocationModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//


struct RMCharacterLocationModel: Codable{
    let name: String
    let url: String
    
    enum CodingKeys: CodingKey {
        case name
        case url
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decode(String.self, forKey: .url)
    }
    
    init(name: String = "", url: String = "") {
        self.name = name
        self.url = url
    }
}
