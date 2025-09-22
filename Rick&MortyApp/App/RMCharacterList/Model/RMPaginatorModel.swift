//
//  RMPaginatorModel.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

struct RMPaginatorModel: Codable{
    let count: Int?
    let pages: Int?
    let next: String?
    let prev: String?
    
    enum CodingKeys: CodingKey {
        case count
        case pages
        case next
        case prev
    }
}

