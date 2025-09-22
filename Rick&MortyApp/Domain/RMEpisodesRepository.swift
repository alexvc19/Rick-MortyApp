//
//  RMEpisodesRepository.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

protocol FetchEpisodesUseCase {
    func execute(from urls: [String]) async throws -> [RMCharacterEpisodeModel]
}
