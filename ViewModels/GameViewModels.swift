import Foundation
import Combine
import SwiftUI

// MARK: - Game ListViewModel
class GameListViewModel: NSObject, ObservableObject {
    @Published var games: [Game] = []
    @Published var isLoading = false
    @Published var error: APIError?
    
    private let apiClient = APIClient.shared
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?
    
    override init() {
        super.init()
    }
    
    // MARK: - Data Loading
    func fetchLiveGames() {
        isLoading = true
        
        apiClient.fetchLiveGames()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.error = error
                }
            } receiveValue: { [weak self] games in
                self?.games = games
            }
            .store(in: &cancellables)
    }
    
    func startAutoRefresh(interval: TimeInterval = 5.0) {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.fetchLiveGames()
        }
    }
    
    func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
    
    deinit {
        stopAutoRefresh()
    }
}

// MARK: - Game DetailViewModel
class GameDetailViewModel: NSObject, ObservableObject {
    @Published var game: Game
    @Published var plays: [Play] = []
    @Published var prediction: GamePrediction?
    @Published var isLoading = false
    @Published var error: APIError?
    @Published var homeTeamStats: TeamStatistics?
    @Published var awayTeamStats: TeamStatistics?
    
    private let apiClient = APIClient.shared
    private var cancellables = Set<AnyCancellable>()
    private var webSocketSubscription: AnyCancellable?
    
    init(game: Game) {
        self.game = game
        super.init()
    }
    
    // MARK: - Data Loading
    func loadGameDetails() {
        isLoading = true
        
        apiClient.fetchGameDetails(gameId: game.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.error = error
                }
            } receiveValue: { [weak self] game in
                self?.game = game
                self?.updatePrediction()
                self?.loadTeamStats()
            }
            .store(in: &cancellables)
    }
    
    func startLiveStream() {
        apiClient.connectToLiveStream(gameId: game.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.error = error
                }
            } receiveValue: { [weak self] play in
                self?.plays.append(play)
                self?.updateGameState(with: play)
                self?.updatePrediction()
            }
            .store(in: &cancellables)
    }
    
    func stopLiveStream() {
        apiClient.closeConnection()
        webSocketSubscription?.cancel()
    }
    
    // MARK: - Analytics
    private func updatePrediction() {
        prediction = AnalyticsEngine.predictGameOutcome(game: game)
    }
    
    private func updateGameState(with play: Play) {
        // Update game object with new play
        game.plays.append(play)
        
        // Update score if it's a scoring play
        if play.type.isScoring {
            if play.team.id == game.homeTeam.id {
                game.homeScore += play.pointValue
            } else {
                game.awayScore += play.pointValue
            }
        }
    }
    
    private func loadTeamStats() {
        apiClient.fetchTeamStats(teamId: game.homeTeam.id)
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] stats in
                self?.homeTeamStats = stats
            }
            .store(in: &cancellables)
        
        apiClient.fetchTeamStats(teamId: game.awayTeam.id)
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] stats in
                self?.awayTeamStats = stats
            }
            .store(in: &cancellables)
    }
}

// MARK: - Player StatsViewModel
class PlayerStatsViewModel: NSObject, ObservableObject {
    @Published var player: Player
    @Published var stats: PlayerStatistics?
    @Published var performanceIndex: Double = 0
    @Published var isLoading = false
    @Published var error: APIError?
    
    private let apiClient = APIClient.shared
    private var cancellables = Set<AnyCancellable>()
    
    init(player: Player) {
        self.player = player
        super.init()
    }
    
    func loadPlayerStats() {
        isLoading = true
        
        apiClient.fetchPlayerStats(playerId: player.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.error = error
                }
            } receiveValue: { [weak self] stats in
                self?.stats = stats
                self?.performanceIndex = AnalyticsEngine.calculatePlayerPerformanceIndex(stats: stats)
            }
            .store(in: &cancellables)
    }
}

// MARK: - Statistics DashboardViewModel
class StatisticsDashboardViewModel: NSObject, ObservableObject {
    @Published var selectedGame: Game?
    @Published var homeTeamStats: TeamStatistics?
    @Published var awayTeamStats: TeamStatistics?
    @Published var homeOffensiveEfficiency: Double = 0
    @Published var awayOffensiveEfficiency: Double = 0
    @Published var homeDefensiveEfficiency: Double = 0
    @Published var awayDefensiveEfficiency: Double = 0
    @Published var momentumData: [(quarter: Int, momentum: Double)] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    init(game: Game) {
        self.selectedGame = game
        super.init()
        calculateEfficiencies()
    }
    
    private func calculateEfficiencies() {
        guard let homeStats = homeTeamStats, let awayStats = awayTeamStats else { return }
        
        let minutes = selectedGame?.quarter ?? 1
        homeOffensiveEfficiency = AnalyticsEngine.calculateOffensiveEfficiency(teamStats: homeStats, gameMinutes: minutes)
        awayOffensiveEfficiency = AnalyticsEngine.calculateOffensiveEfficiency(teamStats: awayStats, gameMinutes: minutes)
        
        homeDefensiveEfficiency = AnalyticsEngine.calculateDefensiveEfficiency(opponentStats: awayStats, gameMinutes: minutes)
        awayDefensiveEfficiency = AnalyticsEngine.calculateDefensiveEfficiency(opponentStats: homeStats, gameMinutes: minutes)
    }
    
    func analyzeMomentum() {
        guard let plays = selectedGame?.plays else { return }
        momentumData = AnalyticsEngine.analyzeMomentum(plays: plays)
    }
}
