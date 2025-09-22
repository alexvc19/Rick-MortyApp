//
//  Rick_MortyAppTests.swift
//  Rick&MortyAppTests
//
//  Created by Alejandro Velasco on 20/09/25.
//

import XCTest
import CoreData
@testable import Rick_MortyApp

final class RMCharacterDetailViewModelTests: XCTestCase {
    var viewModel: RMCharacterDetailViewModel!
    var mockFetchEpisodesUseCase: MockFetchEpisodesUseCase!
    var mockContext: NSManagedObjectContext!
    var mockCharacter: RMCharacterModel!
    var persistentContainer: NSPersistentContainer!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        
        persistentContainer = NSPersistentContainer.inMemoryContainer()
               mockContext = persistentContainer.viewContext
               
               mockCharacter = RMCharacterModel.createForTesting()
               
               mockFetchEpisodesUseCase = MockFetchEpisodesUseCase()
               viewModel = RMCharacterDetailViewModel(
                   character: mockCharacter,
                   fetchEpisodesUseCase: mockFetchEpisodesUseCase,
                   context: mockContext
               )
    }
    
    override func tearDownWithError() throws {
        viewModel = nil
        mockFetchEpisodesUseCase = nil
        mockContext = nil
        mockCharacter = nil
        try super.tearDownWithError()
    }
    
    // Test cargar episodios desde API cuando no hay datos locales
    func testLoadEpisodesFromAPIWhenNoLocalData() async {
        let mockEpisodes = [
            RMCharacterEpisodeModel.createForTesting(
                id: 1,
                name: "Pilot",
                code: "S01E01",
                characters: ["https://rickandmortyapi.com/api/character/1"]
            ),
            RMCharacterEpisodeModel.createForTesting(
                id: 2,
                name: "Lawnmower Dog",
                code: "S01E02",
                characters: ["https://rickandmortyapi.com/api/character/1"]
            )
        ]
        mockFetchEpisodesUseCase.mockEpisodes = mockEpisodes
        
        await viewModel.loadEpisodes()
        
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.isOfflineMessageVisible)
        XCTAssertEqual(viewModel.episodes.count, 2)
        XCTAssertEqual(viewModel.episodes[0].name, "Pilot")
        XCTAssertEqual(viewModel.episodes[1].name, "Lawnmower Dog")
        
        let fetchRequest: NSFetchRequest<EpisodeEntity> = EpisodeEntity.fetchRequest()
        do {
            let savedEpisodes = try mockContext.fetch(fetchRequest)
            XCTAssertEqual(savedEpisodes.count, 2)
        } catch {
            XCTFail("Error fetching saved episodes: \(error)")
        }
    }
    
    // Test marcar episodio como visto y guardar en Core Data
    func testToggleEpisodeWatched() {
        let episode = RMCharacterEpisodeModel.createForTesting(
            id: 1,
            name: "Pilot",
            code: "S01E01",
            characters: ["https://rickandmortyapi.com/api/character/1"]
        )
        
        viewModel.episodes = [episode]
        
        viewModel.toggleEpisodeWatched(episode)
        
        XCTAssertTrue(viewModel.episodes[0].isWatched)
        
        let fetchRequest: NSFetchRequest<EpisodeEntity> = EpisodeEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", 1)
        
        do {
            let results = try mockContext.fetch(fetchRequest)
            XCTAssertEqual(results.count, 1)
            XCTAssertTrue(results.first?.isWatched ?? false)
            XCTAssertEqual(results.first?.name, "Pilot")
        } catch {
            XCTFail("Error fetching toggled episode: \(error)")
        }
    }
    
    // Test mostrar mensaje offline cuando falla la carga de API
    func testShowOfflineMessageWhenAPIFails() async {
        mockFetchEpisodesUseCase.shouldThrowError = true
        
        await viewModel.loadEpisodes()
        
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertTrue(viewModel.isOfflineMessageVisible)
        XCTAssertTrue(viewModel.episodes.isEmpty)
    }
    
    // Test toggle favorite state
    func testToggleFavorite() {
        XCTAssertFalse(viewModel.isFavorite)
        
        viewModel.toggleFavorite()
        
        XCTAssertTrue(viewModel.isFavorite)
        
        let fetchRequest: NSFetchRequest<CharacterEntity> = CharacterEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", mockCharacter.id)
        
        do {
            let results = try mockContext.fetch(fetchRequest)
            XCTAssertEqual(results.count, 1)
            XCTAssertTrue(results.first?.isFavorite ?? false)
            XCTAssertEqual(results.first?.name, "Rick Sanchez")
        } catch {
            XCTFail("Error fetching favorite character: \(error)")
        }
        
        viewModel.toggleFavorite()
        
        XCTAssertFalse(viewModel.isFavorite)
    }
}

class MockFetchEpisodesUseCase: FetchEpisodesUseCase {
    var mockEpisodes: [RMCharacterEpisodeModel] = []
    var shouldThrowError = false
    var executeCalled = false
    
    func execute(from ids: [String]) async throws -> [RMCharacterEpisodeModel] {
        executeCalled = true
        
        if shouldThrowError {
            throw NSError(domain: "TestError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Mock API Error"])
        }
        
        return mockEpisodes
    }
}

extension NSPersistentContainer {
    static func inMemoryContainer() -> NSPersistentContainer {
        let container = NSPersistentContainer(name: "RickAndMorty")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Failed to load in-memory store: \(error)")
            }
        }
        
        return container
    }
}


extension RMCharacterEpisodeModel {
    static func createForTesting(
        id: Int = 1,
        name: String = "Pilot",
        airDate: String = "December 2, 2013",
        code: String = "S01E01",
        characters: [String] = ["https://rickandmortyapi.com/api/character/1"],
        url: String = "https://rickandmortyapi.com/api/episode/1",
        created: String = "2017-11-10T12:56:33.798Z",
        isWatched: Bool = false,
        context: NSManagedObjectContext
    ) -> RMCharacterEpisodeModel {
        
        let entity = EpisodeEntity(context: context)
        entity.id = Int64(id)
        entity.name = name
        entity.airDate = airDate
        entity.code = code
        entity.characters = characters as NSObject
        entity.url = url
        entity.created = created
        entity.isWatched = isWatched
        
        return RMCharacterEpisodeModel(entity: entity)
    }
    
    static func createForTesting(
        id: Int = 1,
        name: String = "Pilot",
        airDate: String = "December 2, 2013",
        code: String = "S01E01",
        characters: [String] = ["https://rickandmortyapi.com/api/character/1"],
        url: String = "https://rickandmortyapi.com/api/episode/1",
        created: String = "2017-11-10T12:56:33.798Z",
        isWatched: Bool = false
    ) -> RMCharacterEpisodeModel {
        let tempContainer = NSPersistentContainer.inMemoryContainer()
        let tempContext = tempContainer.viewContext
        
        return createForTesting(
            id: id,
            name: name,
            airDate: airDate,
            code: code,
            characters: characters,
            url: url,
            created: created,
            isWatched: isWatched,
            context: tempContext
        )
    }
}

extension RMCharacterModel {
    static func createForTesting(
        id: Int = 1,
        name: String = "Rick Sanchez",
        status: String = "Alive",
        species: String = "Human",
        type: String = "",
        gender: String = "Male",
        origin: RMOriginModel = RMOriginModel.createForTesting(),
        location: RMCharacterLocationModel = RMCharacterLocationModel.createForTesting(),
        image: String = "https://rickandmortyapi.com/api/character/avatar/1.jpeg",
        episode: [String] = ["https://rickandmortyapi.com/api/episode/1", "https://rickandmortyapi.com/api/episode/2"],
        url: String = "https://rickandmortyapi.com/api/character/1",
        created: String = "2017-11-04T18:48:46.250Z"
    ) -> RMCharacterModel {
        let originJSON = "{\"name\":\"\(origin.name)\",\"url\":\"\(origin.url)\"}"
        let locationJSON = "{\"name\":\"\(location.name)\",\"url\":\"\(location.url)\"}"
        let episodeJSON = "[\"\(episode.joined(separator: "\",\""))\"]"
        
        let jsonString = """
        {
            "id": \(id),
            "name": "\(name)",
            "status": "\(status)",
            "species": "\(species)",
            "type": "\(type)",
            "gender": "\(gender)",
            "origin": \(originJSON),
            "location": \(locationJSON),
            "image": "\(image)",
            "episode": \(episodeJSON),
            "url": "\(url)",
            "created": "\(created)"
        }
        """
        
        let decoder = JSONDecoder()
        do {
            let data = jsonString.data(using: .utf8)!
            return try decoder.decode(RMCharacterModel.self, from: data)
        } catch {
            fatalError("Failed to create test character: \(error), JSON: \(jsonString)")
        }
    }
}

extension RMOriginModel {
    static func createForTesting(name: String = "Earth", url: String = "https://rickandmortyapi.com/api/location/1") -> RMOriginModel {
        let jsonString = """
        {
            "name": "\(name)",
            "url": "\(url)"
        }
        """
        let decoder = JSONDecoder()
        do {
            let data = jsonString.data(using: .utf8)!
            return try decoder.decode(RMOriginModel.self, from: data)
        } catch {
            fatalError("Failed to create test origin: \(error)")
        }
    }
}

extension RMCharacterLocationModel {
    static func createForTesting(name: String = "Earth", url: String = "https://rickandmortyapi.com/api/location/20") -> RMCharacterLocationModel {
        let jsonString = """
        {
            "name": "\(name)",
            "url": "\(url)"
        }
        """
        
        let decoder = JSONDecoder()
        do {
            let data = jsonString.data(using: .utf8)!
            return try decoder.decode(RMCharacterLocationModel.self, from: data)
        } catch {
            fatalError("Failed to create test location: \(error)")
        }
    }
}
