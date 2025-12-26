import Foundation

// MARK: - Prediction Model (Machine Learning Integration)
class PredictionModel {
    
    // Simplified logistic regression model for game outcome prediction
    struct ModelWeights {
        let scoreDiffWeight: Double = 0.4
        let timeWeight: Double = 0.3
        let momentumWeight: Double = 0.2
        let homeCourtWeight: Double = 0.1
    }
    
    private let weights = ModelWeights()
    
    // MARK: - Game Outcome Prediction
    func predictGameOutcome(game: Game) -> (homeWinProbability: Double, confidence: Double) {
        let scoreDiff = Double(game.homeScore - game.awayScore)
        let timeRemaining = Double(game.timeRemaining)
        let totalTime = 48 * 60.0
        let timeElapsed = totalTime - timeRemaining
        
        // Normalize factors
        let normalizedScoreDiff = tanh(scoreDiff / 20.0)
        let normalizedTime = timeElapsed / totalTime
        
        // Calculate momentum from recent plays
        let momentum = calculateMomentum(plays: game.plays)
        
        // Home court advantage factor
        let homeCourtFactor = 0.05
        
        // Combined prediction
        let prediction = logisticFunction(
            x: normalizedScoreDiff * weights.scoreDiffWeight +
               normalizedTime * weights.timeWeight +
               momentum * weights.momentumWeight +
               homeCourtFactor * weights.homeCourtWeight
        )
        
        // Confidence increases with time elapsed
        let confidence = min(normalizedTime + 0.3, 1.0)
        
        return (prediction, confidence)
    }
    
    // MARK: - Player Performance Prediction
    func predictPlayerPerformance(
        playerStats: PlayerStatistics,
        leagueAverages: PlayerStatistics
    ) -> PlayerPerformancePrediction {
        let pointsDeviation = Double(playerStats.points - leagueAverages.points)
        let efficiencyDeviation = (playerStats.fieldGoalPercentage - leagueAverages.fieldGoalPercentage)
        let usageRate = Double(playerStats.fieldGoalsAttempted) / Double(playerStats.minutesPlayed + 1)
        
        // Predict next game performance based on current trends
        let predictedPoints = playerStats.points + Int(pointsDeviation * 0.7)
        let predictedEfficiency = logisticFunction(x: efficiencyDeviation)
        
        return PlayerPerformancePrediction(
            predictedPoints: max(0, predictedPoints),
            predictedEfficiency: predictedEfficiency,
            predictedUsageRate: usageRate
        )
    }
    
    // MARK: - Helper Functions
    private func logisticFunction(x: Double) -> Double {
        return 1.0 / (1.0 + exp(-x))
    }
    
    private func calculateMomentum(plays: [Play], windowSize: Int = 5) -> Double {
        guard !plays.isEmpty else { return 0 }
        
        let recentPlays = Array(plays.suffix(windowSize))
        let scoringPlays = recentPlays.filter { $0.type.isScoring }
        
        return Double(scoringPlays.count) / Double(windowSize)
    }
}

// MARK: - Player Performance Prediction
struct PlayerPerformancePrediction: Codable {
    let predictedPoints: Int
    let predictedEfficiency: Double
    let predictedUsageRate: Double
}

// MARK: - Core ML Model Integration (for future enhancement)
/*
import CoreML

class CoreMLPredictionModel {
    private var model: MLModel?
    
    init(modelName: String) {
        // Load trained Core ML model
        if let modelAsset = NSDataAsset(name: modelName) {
            do {
                self.model = try MLModel(contentsOf: modelAsset.data as! URL)
            } catch {
                print("Error loading Core ML model: \(error)")
            }
        }
    }
    
    func predictGameOutcome(features: [Double]) -> Double? {
        // Convert features to MLFeatureProvider
        // Run prediction
        // Return result
        return nil
    }
}
*/
