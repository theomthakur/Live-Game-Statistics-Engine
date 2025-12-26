import Foundation
import CoreData

// MARK: - Core Data Manager
class CoreDataManager: NSObject {
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "GameStatistics")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    // MARK: - Save Operations
    func saveContext() {
        let context = viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Save error: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    // MARK: - Game Caching
    func cacheGame(_ game: Game) {
        let fetchRequest: NSFetchRequest<CachedGameEntity> = CachedGameEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", game.id)
        
        do {
            let results = try viewContext.fetch(fetchRequest)
            let entity = results.first ?? CachedGameEntity(context: viewContext)
            
            entity.id = game.id
            entity.homeTeamName = game.homeTeam.name
            entity.awayTeamName = game.awayTeam.name
            entity.homeScore = Int32(game.homeScore)
            entity.awayScore = Int32(game.awayScore)
            entity.status = game.status.rawValue
            entity.timestamp = Date()
            
            saveContext()
        } catch {
            print("Error caching game: \(error)")
        }
    }
    
    func fetchCachedGames() -> [CachedGameEntity] {
        let fetchRequest: NSFetchRequest<CachedGameEntity> = CachedGameEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \CachedGameEntity.timestamp, ascending: false)]
        
        do {
            return try viewContext.fetch(fetchRequest)
        } catch {
            print("Error fetching cached games: \(error)")
            return []
        }
    }
    
    // MARK: - Play Caching
    func cachePlay(_ play: Play, forGameId gameId: String) {
        let entity = CachedPlayEntity(context: viewContext)
        entity.id = play.id
        entity.gameId = gameId
        entity.playType = play.type.rawValue
        entity.description_text = play.description
        entity.pointValue = Int32(play.pointValue)
        entity.timestamp = play.timestamp
        entity.quarter = Int32(play.quarter)
        
        saveContext()
    }
    
    func fetchCachedPlays(forGameId gameId: String) -> [CachedPlayEntity] {
        let fetchRequest: NSFetchRequest<CachedPlayEntity> = CachedPlayEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "gameId == %@", gameId)
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \CachedPlayEntity.timestamp, ascending: true)]
        
        do {
            return try viewContext.fetch(fetchRequest)
        } catch {
            print("Error fetching cached plays: \(error)")
            return []
        }
    }
    
    // MARK: - Prediction Caching
    func cachePrediction(_ prediction: GamePrediction) {
        let entity = CachedPredictionEntity(context: viewContext)
        entity.gameId = prediction.gameId
        entity.homeWinProbability = prediction.homeWinProbability
        entity.awayWinProbability = prediction.awayWinProbability
        entity.predictedHomeFinal = Int32(prediction.predictedFinalScore.home)
        entity.predictedAwayFinal = Int32(prediction.predictedFinalScore.away)
        entity.confidence = prediction.confidence
        entity.timestamp = prediction.generatedAt
        
        saveContext()
    }
    
    func fetchLatestPrediction(forGameId gameId: String) -> CachedPredictionEntity? {
        let fetchRequest: NSFetchRequest<CachedPredictionEntity> = CachedPredictionEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "gameId == %@", gameId)
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \CachedPredictionEntity.timestamp, ascending: false)]
        fetchRequest.fetchLimit = 1
        
        do {
            return try viewContext.fetch(fetchRequest).first
        } catch {
            print("Error fetching prediction: \(error)")
            return nil
        }
    }
}

// MARK: - Core Data Entities
@objc(CachedGameEntity)
public class CachedGameEntity: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var homeTeamName: String
    @NSManaged public var awayTeamName: String
    @NSManaged public var homeScore: Int32
    @NSManaged public var awayScore: Int32
    @NSManaged public var status: String
    @NSManaged public var timestamp: Date
}

@objc(CachedPlayEntity)
public class CachedPlayEntity: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var gameId: String
    @NSManaged public var playType: String
    @NSManaged public var description_text: String
    @NSManaged public var pointValue: Int32
    @NSManaged public var timestamp: Date
    @NSManaged public var quarter: Int32
}

@objc(CachedPredictionEntity)
public class CachedPredictionEntity: NSManagedObject {
    @NSManaged public var gameId: String
    @NSManaged public var homeWinProbability: Double
    @NSManaged public var awayWinProbability: Double
    @NSManaged public var predictedHomeFinal: Int32
    @NSManaged public var predictedAwayFinal: Int32
    @NSManaged public var confidence: Double
    @NSManaged public var timestamp: Date
}
