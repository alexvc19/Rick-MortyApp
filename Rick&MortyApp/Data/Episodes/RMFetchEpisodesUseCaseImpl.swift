//
//  RMFetchEpisodesUseCaseImpl.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Foundation

final class RMFetchEpisodesUseCaseImpl: FetchEpisodesUseCase {
    private let client: any ClientHttpInputProtocol

    init(client: any ClientHttpInputProtocol) {
        self.client = client
    }

    func execute(from urls: [String]) async throws -> [RMCharacterEpisodeModel] {
        let ids = urls.compactMap { urlStr -> String? in
            guard let url = URL(string: urlStr) else { return nil }
            let last = url.lastPathComponent
            return last.isEmpty ? nil : last
        }

        let uniqueIds = Array(Set(ids))
        guard !uniqueIds.isEmpty else { return [] }

        let joined = uniqueIds.joined(separator: ",")
        let urlString = ConstansUrl.episodesURL(ids: [joined])

        if uniqueIds.count == 1 {
            let episode: RMCharacterEpisodeModel = try await client.get(url: urlString, model: RMCharacterEpisodeModel.self)
            return [episode]
        } else {
            let episodes: [RMCharacterEpisodeModel] = try await client.get(url: urlString, model: [RMCharacterEpisodeModel].self)
            return episodes
        }
    }
}
