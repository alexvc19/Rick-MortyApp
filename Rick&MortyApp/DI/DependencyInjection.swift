//
//  DependencyInjection.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import Swinject

final class AppDI {
    static let shared = AppDI()
    let container = Container()
    
    private init() {
        registerDependencies()
    }
    
    private func registerDependencies() {
        // MARK: - Data Layer
        container.register(ClientHttp.self) { _ in
            ClientHttp()
        }
        
        container.register(CharactersRepository.self) { r in
            RMCharactersRepositoryImpl(client: r.resolve(ClientHttp.self)!)
        }
        
        // MARK: - Domain Layer
        container.register(FetchCharactersUseCase.self) { r in
            RMFetchCharactersUseCaseImpl(repository: r.resolve(CharactersRepository.self)!)
        }
        
        container.register(FetchEpisodesUseCase.self) { r in
            RMFetchEpisodesUseCaseImpl(client: r.resolve(ClientHttp.self)!)
        }
        
        // MARK: - Presentation Layer
        container.register(RMCharactersListViewModel.self) { r in
            RMCharactersListViewModel(
                fetchCharactersUseCase: r.resolve(FetchCharactersUseCase.self)!
            )
        }
        
        container.register(RMCharacterDetailViewModel.self) { (r, character: RMCharacterModel) in
            RMCharacterDetailViewModel(
                character: character,
                fetchEpisodesUseCase: r.resolve(FetchEpisodesUseCase.self)!
            )
        }
    }
}
