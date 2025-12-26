import Foundation

// MARK: - Game Model
struct Game: Identifiable, Codable {
    let id: String
    let homeTeam: Team
    let awayTeam: Team
    var homeScore: Int
    var awayScore: Int
    let startTime: Date
    var endTime: Date?
    var status: GameStatus
    var quarter: Int
    var timeRemaining: Int // in seconds
    let venue: String
    var plays: [Play] = []
    
    enum GameStatus: String, Codable {
        case scheduled
        case live
        case halftime
        case finished
        case postponed
    }
    
    var isLive: Bool {
        status == .live || status == .halftime
    }
    
    var winProbability: (home: Double, away: Double) {
        // Simplified win probability calculation
        let totalScore = Double(homeScore + awayScore)
        guard totalScore > 0 else { return (0.5, 0.5) }
        let homeProb = Double(homeScore) / totalScore
        return (homeProb, 1.0 - homeProb)
    }
}

// MARK: - Team Model
struct Team: Identifiable, Codable {
    let id: String
    let name: String
    let abbreviation: String
    let logoURL: String
    var players: [Player] = []
    
    var teamStats: TeamStatistics {
        let stats = players.reduce(TeamStatistics()) { current, player in
            var updated = current
            updated.pointsFor += player.stats.points
            updated.rebounds += player.stats.rebounds
            updated.assists += player.stats.assists
            updated.turnovers += player.stats.turnovers
            updated.steals += player.stats.steals
            updated.blocks += player.stats.blocks
            updated.fouls += player.stats.fouls
            return updated
        }
        return stats
    }
}

// MARK: - Player Model
struct Player: Identifiable, Codable {
    let id: String
    let name: String
    let number: Int
    let position: String
    let stats: PlayerStatistics
    var isActive: Bool = true
    var foulCount: Int = 0
    var plusMinus: Int = 0 // +/- rating
}

// MARK: - Play Model
struct Play: Identifiable, Codable {
    let id: String
    let timestamp: Date
    let quarter: Int
    let type: PlayType
    let player: Player?
    let team: Team
    let description: String
    let pointValue: Int
    
    enum PlayType: String, Codable {
        case twoPointer
        case threePointer
        case freeThrow
        case rebound
        case assist
        case turnover
        case foul
        case steal
        case block
        case substitution
    }
}

// MARK: - Statistics Models
struct PlayerStatistics: Codable {
    var points: Int = 0
    var rebounds: Int = 0
    var assists: Int = 0
    var turnovers: Int = 0
    var steals: Int = 0
    var blocks: Int = 0
    var fouls: Int = 0
    var fieldGoalsAttempted: Int = 0
    var fieldGoalsMade: Int = 0
    var threePointAttempted: Int = 0
    var threePointMade: Int = 0
    var freeThrowAttempted: Int = 0
    var freeThrowMade: Int = 0
    var minutesPlayed: Int = 0
    
    var fieldGoalPercentage: Double {
        guard fieldGoalsAttempted > 0 else { return 0 }
        return Double(fieldGoalsMade) / Double(fieldGoalsAttempted)
    }
    
    var threePointPercentage: Double {
        guard threePointAttempted > 0 else { return 0 }
        return Double(threePointMade) / Double(threePointAttempted)
    }
    
    var freeThrowPercentage: Double {
        guard freeThrowAttempted > 0 else { return 0 }
        return Double(freeThrowMade) / Double(freeThrowAttempted)
    }
    
    // Player Efficiency Rating (PER) - Simplified
    var playerEfficiencyRating: Double {
        let numerator = points + rebounds + assists + steals + blocks - 
                       (fieldGoalsAttempted - fieldGoalsMade) - (freeThrowAttempted - freeThrowMade) - turnovers
        guard minutesPlayed > 0 else { return 0 }
        return Double(numerator) / Double(minutesPlayed)
    }
}

struct TeamStatistics: Codable {
    var pointsFor: Int = 0
    var rebounds: Int = 0
    var assists: Int = 0
    var turnovers: Int = 0
    var steals: Int = 0
    var blocks: Int = 0
    var fouls: Int = 0
}

// MARK: - Game Prediction Model
struct GamePrediction: Codable {
    let gameId: String
    let homeWinProbability: Double
    let awayWinProbability: Double
    let predictedFinalScore: (home: Int, away: Int)
    let confidence: Double // 0.0 to 1.0
    let generatedAt: Date
}
