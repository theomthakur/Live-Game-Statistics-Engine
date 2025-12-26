import XCTest
@testable import GameStatistics

// MARK: - Analytics Engine Tests
class AnalyticsEngineTests: XCTestCase {
    
    func testWinProbabilityCalculation() {
        let game = Game(
            id: "test_game_1",
            homeTeam: Team(id: "team_1", name: "Lakers", abbreviation: "LAL", logoURL: ""),
            awayTeam: Team(id: "team_2", name: "Celtics", abbreviation: "BOS", logoURL: ""),
            homeScore: 60,
            awayScore: 50,
            startTime: Date(),
            status: .live,
            quarter: 3,
            timeRemaining: 600,
            venue: "Arena"
        )
        
        let (homeProb, awayProb) = AnalyticsEngine.calculateWinProbability(for: game)
        
        XCTAssertGreaterThan(homeProb, awayProb, "Home team should have higher win probability")
        XCTAssertEqual(homeProb + awayProb, 1.0, accuracy: 0.001)
    }
    
    func testPlayerPerformanceIndex() {
        let stats = PlayerStatistics(
            points: 25,
            rebounds: 8,
            assists: 5,
            turnovers: 2,
            steals: 2,
            blocks: 1,
            fouls: 2,
            fieldGoalsAttempted: 15,
            fieldGoalsMade: 10,
            threePointAttempted: 4,
            threePointMade: 2,
            freeThrowAttempted: 5,
            freeThrowMade: 4,
            minutesPlayed: 32
        )
        
        let index = AnalyticsEngine.calculatePlayerPerformanceIndex(stats: stats)
        XCTAssertGreaterThan(index, 0)
    }
    
    func testOffensiveEfficiency() {
        let teamStats = TeamStatistics(
            pointsFor: 110,
            rebounds: 45,
            assists: 25,
            turnovers: 12,
            steals: 8,
            blocks: 5,
            fouls: 18
        )
        
        let efficiency = AnalyticsEngine.calculateOffensiveEfficiency(teamStats: teamStats, gameMinutes: 24)
        XCTAssertGreaterThan(efficiency, 0)
    }
}

// MARK: - Data Model Tests
class GameModelTests: XCTestCase {
    
    func testGameCreation() {
        let homeTeam = Team(id: "t1", name: "Team A", abbreviation: "TA", logoURL: "")
        let awayTeam = Team(id: "t2", name: "Team B", abbreviation: "TB", logoURL: "")
        
        let game = Game(
            id: "g1",
            homeTeam: homeTeam,
            awayTeam: awayTeam,
            homeScore: 50,
            awayScore: 45,
            startTime: Date(),
            status: .live,
            quarter: 2,
            timeRemaining: 600,
            venue: "Test Arena"
        )
        
        XCTAssertEqual(game.homeScore, 50)
        XCTAssertTrue(game.isLive)
    }
    
    func testPlayerStatistics() {
        var stats = PlayerStatistics()
        stats.points = 20
        stats.rebounds = 5
        stats.fieldGoalsAttempted = 10
        stats.fieldGoalsMade = 8
        
        XCTAssertEqual(stats.fieldGoalPercentage, 0.8, accuracy: 0.001)
    }
}

// MARK: - Prediction Model Tests
class PredictionModelTests: XCTestCase {
    
    func testGameOutcomePrediction() {
        let model = PredictionModel()
        let game = Game(
            id: "pred_test_1",
            homeTeam: Team(id: "t1", name: "Team A", abbreviation: "TA", logoURL: ""),
            awayTeam: Team(id: "t2", name: "Team B", abbreviation: "TB", logoURL: ""),
            homeScore: 55,
            awayScore: 50,
            startTime: Date(),
            status: .live,
            quarter: 2,
            timeRemaining: 1200,
            venue: "Arena"
        )
        
        let (probability, confidence) = model.predictGameOutcome(game: game)
        
        XCTAssertGreaterThanOrEqual(probability, 0.0)
        XCTAssertLessThanOrEqual(probability, 1.0)
        XCTAssertGreaterThan(confidence, 0.0)
    }
    
    func testPlayerPerformancePrediction() {
        let model = PredictionModel()
        let playerStats = PlayerStatistics(
            points: 20,
            rebounds: 5,
            assists: 3,
            turnovers: 2,
            steals: 1,
            blocks: 0,
            fouls: 2,
            fieldGoalsAttempted: 15,
            fieldGoalsMade: 8,
            threePointAttempted: 3,
            threePointMade: 1,
            freeThrowAttempted: 4,
            freeThrowMade: 3,
            minutesPlayed: 28
        )
        
        let leagueAverages = PlayerStatistics(
            points: 18,
            rebounds: 4,
            assists: 3,
            turnovers: 2,
            steals: 1,
            blocks: 0,
            fouls: 2,
            fieldGoalsAttempted: 14,
            fieldGoalsMade: 6,
            threePointAttempted: 2,
            threePointMade: 0,
            freeThrowAttempted: 3,
            freeThrowMade: 2,
            minutesPlayed: 26
        )
        
        let prediction = model.predictPlayerPerformance(
            playerStats: playerStats,
            leagueAverages: leagueAverages
        )
        
        XCTAssertGreaterThan(prediction.predictedPoints, 0)
        XCTAssertGreaterThanOrEqual(prediction.predictedEfficiency, 0.0)
        XCTAssertLessThanOrEqual(prediction.predictedEfficiency, 1.0)
    }
}

// MARK: - Core Data Manager Tests
class CoreDataManagerTests: XCTestCase {
    
    var manager: CoreDataManager!
    
    override func setUp() {
        super.setUp()
        manager = CoreDataManager()
    }
    
    override func tearDown() {
        super.tearDown()
        // Clean up test data
    }
    
    func testGameCaching() {
        let game = Game(
            id: "cache_test_1",
            homeTeam: Team(id: "t1", name: "Team A", abbreviation: "TA", logoURL: ""),
            awayTeam: Team(id: "t2", name: "Team B", abbreviation: "TB", logoURL: ""),
            homeScore: 50,
            awayScore: 45,
            startTime: Date(),
            status: .live,
            quarter: 2,
            timeRemaining: 600,
            venue: "Arena"
        )
        
        manager.cacheGame(game)
        
        let cachedGames = manager.fetchCachedGames()
        XCTAssertGreaterThan(cachedGames.count, 0)
    }
}

// MARK: - API Client Tests (Mock)
class APIClientTests: XCTestCase {
    
    var apiClient: APIClient!
    
    override func setUp() {
        super.setUp()
        apiClient = APIClient()
    }
    
    func testAPIClientInitialization() {
        XCTAssertNotNil(apiClient)
    }
}

// MARK: - Performance Tests
class PerformanceTests: XCTestCase {
    
    func testWinProbabilityPerformance() {
        let game = Game(
            id: "perf_test_1",
            homeTeam: Team(id: "t1", name: "Team A", abbreviation: "TA", logoURL: ""),
            awayTeam: Team(id: "t2", name: "Team B", abbreviation: "TB", logoURL: ""),
            homeScore: 50,
            awayScore: 45,
            startTime: Date(),
            status: .live,
            quarter: 2,
            timeRemaining: 600,
            venue: "Arena"
        )
        
        measure {
            _ = AnalyticsEngine.calculateWinProbability(for: game)
        }
    }
    
    func testPlayerPerformanceIndexPerformance() {
        let stats = PlayerStatistics(
            points: 25,
            rebounds: 8,
            assists: 5,
            turnovers: 2,
            steals: 2,
            blocks: 1,
            fouls: 2,
            fieldGoalsAttempted: 15,
            fieldGoalsMade: 10,
            threePointAttempted: 4,
            threePointMade: 2,
            freeThrowAttempted: 5,
            freeThrowMade: 4,
            minutesPlayed: 32
        )
        
        measure {
            _ = AnalyticsEngine.calculatePlayerPerformanceIndex(stats: stats)
        }
    }
}
