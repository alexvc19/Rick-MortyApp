//
//  ConstantsUrl.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation
class ConstansUrl{
    private static let baseURL = "https://rickandmortyapi.com/api"
    
    static func charactersURL(name: String? = nil, status: String? = nil, species: String? = nil, page: Int = 1) -> String {
        var queryItems: [String] = []
        
        if let name = name, !name.isEmpty {
            if let encoded = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
                queryItems.append("name=\(encoded)")
            }
        }
        
        if let status = status, status.lowercased() != "all" {
            queryItems.append("status=\(status.lowercased())")
        }
        
        if let species = species, species.lowercased() != "all" {
            if let encoded = species.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
                queryItems.append("species=\(encoded)")
            }
        }
        
        let query = queryItems.joined(separator: "&")
        return "\(baseURL)/character?page=\(page)" + (query.isEmpty ? "" : "&\(query)")
    }
    static func episodesURL(ids: [String]) -> String {
        let joined = ids.joined(separator: ",")
        return "\(baseURL)/episode/\(joined)"
    }
}
