import Foundation
import Combine

// MARK: - Analytics Engine
class AnalyticsEngine {
    
    // MARK: - Win Probability Calculation
    /// Calculate win probability using simplified Logistic Regression model
    static func calculateWinProbability(for game: Game) -> (home: Double, away: Double) {
        let scoreDiff = Double(game.homeScore - game.awayScore)
        let timeRemaining = Double(game.timeRemaining)
        let totalTime = 48 * 60.0 // 48 minutes in NBA/FIBA
        
        let timeElapsed = totalTime - timeRemaining
        let timeWeight = timeElapsed / totalTime
        
        // Logistic function parameters
        let scale = 0.01
        let winProb = 1.0 / (1.0 + exp(-scale * scoreDiff * (1.0 + timeWeight)))
        
        return (winProb, 1.0 - winProb)
    }
    
    // MARK: - Player Performance Rating
    /// Advanced Player Performance Index
    static func calculatePlayerPerformanceIndex(stats: PlayerStatistics) -> Double {
        let pointContribution = Double(stats.points) * 1.0
        let reboundContribution = Double(stats.rebounds) * 0.7
        let assistContribution = Double(stats.assists) * 1.2
        let stealContribution = Double(stats.steals) * 1.5
        let blockContribution = Double(stats.blocks) * 1.5
        
        let negativeContribution = Double(stats.turnovers) * -1.0 + Double(stats.fouls) * -0.5
        
        let efficiency = (stats.fieldGoalPercentage + stats.threePointPercentage + stats.freeThrowPercentage) / 3.0
        let efficiencyMultiplier = efficiency * 0.5
        
        let baseIndex = pointContribution + reboundContribution + assistContribution + 
                       stealContribution + blockContribution + negativeContribution
        
        return (baseIndex * (1.0 + efficiencyMultiplier)) / Double(stats.minutesPlayed + 1)
    }
    
    // MARK: - Game Prediction
    /// Predict final score and outcome
    static func predictGameOutcome(game: Game) -> GamePrediction {
        let homeWinProb = calculateWinProbability(for: game).home
        
        // Simple linear regression for final score
        let homeScoreTrend = Double(game.homeScore) / (Double(game.timeRemaining + 1) / 2880.0)
        let awayScoreTrend = Double(game.awayScore) / (Double(game.timeRemaining + 1) / 2880.0)
        
        let predictedHomeFinal = Int(homeScoreTrend * 48.0) // Scale to full game
        let predictedAwayFinal = Int(awayScoreTrend * 48.0)
        
        return GamePrediction(
            gameId: game.id,
            homeWinProbability: homeWinProb,
            awayWinProbability: 1.0 - homeWinProb,
            predictedFinalScore: (predictedHomeFinal, predictedAwayFinal),
            confidence: 0.75, // Placeholder
            generatedAt: Date()
        )
    }
    
    // MARK: - Team Analytics
    /// Calculate team offensive efficiency (points per 100 possessions)
    static func calculateOffensiveEfficiency(teamStats: TeamStatistics, gameMinutes: Int) -> Double {
        guard gameMinutes > 0 else { return 0 }
        let possessions = Double(gameMinutes * 100)
        return Double(teamStats.pointsFor) * possessions / 48.0 // Normalized to full game
    }
    
    /// Calculate team defensive efficiency
    static func calculateDefensiveEfficiency(opponentStats: TeamStatistics, gameMinutes: Int) -> Double {
        guard gameMinutes > 0 else { return 0 }
        let possessions = Double(gameMinutes * 100)
        return Double(opponentStats.pointsFor) * possessions / 48.0
    }
    
    // MARK: - Play-by-Play Analysis
    /// Analyze momentum shifts in game
    static func analyzeMomentum(plays: [Play], windowSize: Int = 10) -> [(quarter: Int, momentum: Double)] {
        var momentum: [(quarter: Int, momentum: Double)] = []
        
        let groupedByQuarter = Dictionary(grouping: plays, by: { $0.quarter })
        
        for (quarter, quarterPlays) in groupedByQuarter.sorted(by: { $0.key < $1.key }) {
            var quarterMomentum = 0.0
            
            for (index, play) in quarterPlays.enumerated() {
                if index % windowSize == 0 && index > 0 {
                    let window = Array(quarterPlays[(index-windowSize)..<index])
                    let pointsInWindow = window.filter { $0.type.isScoring }.reduce(0) { $0 + $1.pointValue }
                    quarterMomentum = Double(pointsInWindow) / Double(windowSize)
                    momentum.append((quarter, quarterMomentum))
                }
            }
        }
        
        return momentum
    }
    
    // MARK: - Comparative Analytics
    /// Compare player performance against league averages
    static func comparePlayerToLeagueAverage(playerStats: PlayerStatistics, leagueAverages: PlayerStatistics) -> [String: Double] {
        return [
            "PPG": Double(playerStats.points) / Double(playerStats.minutesPlayed + 1) - Double(leagueAverages.points) / Double(leagueAverages.minutesPlayed + 1),
            "Rebounds": Double(playerStats.rebounds) / Double(playerStats.minutesPlayed + 1) - Double(leagueAverages.rebounds) / Double(leagueAverages.minutesPlayed + 1),
            "Assists": Double(playerStats.assists) / Double(playerStats.minutesPlayed + 1) - Double(leagueAverages.assists) / Double(leagueAverages.minutesPlayed + 1),
            "FG%": playerStats.fieldGoalPercentage - leagueAverages.fieldGoalPercentage,
            "3P%": playerStats.threePointPercentage - leagueAverages.threePointPercentage,
            "FT%": playerStats.freeThrowPercentage - leagueAverages.freeThrowPercentage
        ]
    }
}

// MARK: - Helper Extension
extension Game.PlayType {
    var isScoring: Bool {
        switch self {
        case .twoPointer, .threePointer, .freeThrow:
            return true
        default:
            return false
        }
    }
}
