//
//  ClientHttpProtocol.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation

protocol ClientHttpInputProtocol: AnyObject {
    func get<T: Codable>(url: String, model: T.Type) async throws -> T
}
protocol ClientHttpOutputProtocol: AnyObject {
    var httpClient: ClientHttpInputProtocol? { get set }
    var bundle: String? { get set }
    
    func returnResponseSucessful(model: Codable)
    func returnResponseWithError(message: String)
}
