import SwiftUI
import Charts

// MARK: - Game Detail View
struct GameDetailView: View {
    @StateObject private var viewModel: GameDetailViewModel
    @State private var selectedTab: DetailTab = .overview
    
    enum DetailTab {
        case overview
        case stats
        case plays
        case prediction
    }
    
    init(game: Game) {
        _viewModel = StateObject(wrappedValue: GameDetailViewModel(game: game))
    }
    
    var body: some View {
        VStack {
            // Score Header
            VStack(spacing: 16) {
                HStack(alignment: .center, spacing: 16) {
                    // Home Team
                    VStack(spacing: 8) {
                        AsyncImage(url: URL(string: viewModel.game.homeTeam.logoURL)) { image in
                            image.resizable()
                        } placeholder: {
                            Image(systemName: "basketball.fill")
                        }
                        .frame(width: 50, height: 50)
                        
                        Text(viewModel.game.homeTeam.abbreviation)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    
                    VStack(alignment: .center, spacing: 4) {
                        HStack(spacing: 12) {
                            Text("\(viewModel.game.homeScore)")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("-")
                                .font(.title3)
                            Text("\(viewModel.game.awayScore)")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        
                        HStack(spacing: 4) {
                            StatusBadge(status: viewModel.game.status)
                            Text("Q\(viewModel.game.quarter)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Away Team
                    VStack(spacing: 8) {
                        AsyncImage(url: URL(string: viewModel.game.awayTeam.logoURL)) { image in
                            image.resizable()
                        } placeholder: {
                            Image(systemName: "basketball.fill")
                        }
                        .frame(width: 50, height: 50)
                        
                        Text(viewModel.game.awayTeam.abbreviation)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                }
                
                VStack(spacing: 4) {
                    Text(viewModel.game.homeTeam.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("vs")
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text(viewModel.game.awayTeam.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            // Tab Selector
            Picker("Detail", selection: $selectedTab) {
                Text("Overview").tag(DetailTab.overview)
                Text("Stats").tag(DetailTab.stats)
                Text("Plays").tag(DetailTab.plays)
                Text("Prediction").tag(DetailTab.prediction)
            }
            .pickerStyle(.segmented)
            .padding()
            
            // Tab Content
            TabContent(viewModel: viewModel, selectedTab: selectedTab)
                .frame(maxHeight: .infinity)
            
            Spacer()
        }
        .navigationTitle("Game Details")
        .onAppear {
            viewModel.loadGameDetails()
            if viewModel.game.isLive {
                viewModel.startLiveStream()
            }
        }
        .onDisappear {
            viewModel.stopLiveStream()
        }
    }
}

// MARK: - Tab Content View
struct TabContent: View {
    @ObservedObject var viewModel: GameDetailViewModel
    let selectedTab: GameDetailView.DetailTab
    
    var body: some View {
        Group {
            switch selectedTab {
            case .overview:
                OverviewTabView(viewModel: viewModel)
            case .stats:
                StatsTabView(homeStats: viewModel.homeTeamStats, awayStats: viewModel.awayTeamStats)
            case .plays:
                PlaysTabView(plays: viewModel.plays)
            case .prediction:
                PredictionTabView(prediction: viewModel.prediction)
            }
        }
    }
}

// MARK: - Overview Tab
struct OverviewTabView: View {
    @ObservedObject var viewModel: GameDetailViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Win Probability
                VStack(alignment: .leading, spacing: 12) {
                    Text("Win Probability")
                        .font(.headline)
                    
                    HStack(alignment: .center, spacing: 16) {
                        VStack(alignment: .leading) {
                            Text(viewModel.game.homeTeam.abbreviation)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(Int(viewModel.game.winProbability.home * 100))%")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(.systemGray6))
                                .frame(height: 16)
                            
                            Capsule()
                                .fill(Color.green)
                                .frame(width: CGFloat(viewModel.game.winProbability.home) * 100, height: 16)
                        }
                        
                        VStack(alignment: .trailing) {
                            Text(viewModel.game.awayTeam.abbreviation)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(Int(viewModel.game.winProbability.away * 100))%")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Venue Info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Venue")
                        .font(.headline)
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(.blue)
                        Text(viewModel.game.venue)
                            .font(.subheadline)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .padding()
        }
    }
}

// MARK: - Stats Tab
struct StatsTabView: View {
    let homeStats: TeamStatistics?
    let awayStats: TeamStatistics?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let homeStats = homeStats, let awayStats = awayStats {
                    StatComparisonView(stat: "Points", home: homeStats.pointsFor, away: awayStats.pointsFor)
                    StatComparisonView(stat: "Rebounds", home: homeStats.rebounds, away: awayStats.rebounds)
                    StatComparisonView(stat: "Assists", home: homeStats.assists, away: awayStats.assists)
                    StatComparisonView(stat: "Steals", home: homeStats.steals, away: awayStats.steals)
                    StatComparisonView(stat: "Blocks", home: homeStats.blocks, away: awayStats.blocks)
                } else {
                    ProgressView()
                }
            }
            .padding()
        }
    }
}

// MARK: - Stat Comparison View
struct StatComparisonView: View {
    let stat: String
    let home: Int
    let away: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(stat)
                .font(.headline)
            
            HStack {
                Text("\(home)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray6))
                    
                    Capsule()
                        .fill(Color.blue)
                        .frame(width: home > away ? 100 : CGFloat(home) / CGFloat(max(home, away)) * 100)
                }
                .frame(height: 8)
                
                Spacer()
                
                Text("\(away)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Plays Tab
struct PlaysTabView: View {
    let plays: [Play]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if plays.isEmpty {
                    VStack {
                        Image(systemName: "clock")
                            .font(.title)
                            .foregroundColor(.gray)
                        Text("No plays recorded yet")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else {
                    ForEach(plays) { play in
                        PlayRowView(play: play)
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Play Row View
struct PlayRowView: View {
    let play: Play
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading) {
                Text(play.team.abbreviation)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
                
                Text(play.description)
                    .font(.subheadline)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                if play.pointValue > 0 {
                    Text("+\(play.pointValue)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                Text("Q\(play.quarter)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Prediction Tab
struct PredictionTabView: View {
    let prediction: GamePrediction?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let prediction = prediction {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Predicted Outcome")
                            .font(.headline)
                        
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Home Team")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(Int(prediction.homeWinProbability * 100))%")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Away Team")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(Int(prediction.awayWinProbability * 100))%")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Predicted Final Score")
                            .font(.headline)
                        
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Home")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(prediction.predictedFinalScore.home)")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            Text("-")
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Away")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(prediction.predictedFinalScore.away)")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Confidence")
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(prediction.confidence * 100))%")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                        
                        ProgressView(value: prediction.confidence)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                } else {
                    ProgressView()
                }
            }
            .padding()
        }
    }
}

// MARK: - Preview
#Preview {
    let sampleGame = Game(
        id: "game_001",
        homeTeam: Team(id: "team_1", name: "Lakers", abbreviation: "LAL", logoURL: ""),
        awayTeam: Team(id: "team_2", name: "Celtics", abbreviation: "BOS", logoURL: ""),
        homeScore: 58,
        awayScore: 52,
        startTime: Date(),
        status: .live,
        quarter: 2,
        timeRemaining: 600,
        venue: "Crypto.com Arena, Los Angeles"
    )
    
    return NavigationView {
        GameDetailView(game: sampleGame)
    }
}
