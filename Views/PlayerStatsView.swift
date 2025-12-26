import SwiftUI

// MARK: - Player Stats View
struct PlayerStatsView: View {
    @StateObject private var viewModel: PlayerStatsViewModel
    
    init(player: Player) {
        _viewModel = StateObject(wrappedValue: PlayerStatsViewModel(player: player))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Player Header
                VStack(spacing: 12) {
                    Text("\(viewModel.player.number)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(viewModel.player.name)
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(viewModel.player.position)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                if let stats = viewModel.stats {
                    // Performance Index
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Performance Index")
                            .font(.headline)
                        
                        HStack {
                            VStack(alignment: .leading) {
                                Text("PPI")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(String(format: "%.2f", viewModel.performanceIndex))
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            
                            Spacer()
                            
                            ZStack {
                                Circle()
                                    .stroke(Color(.systemGray6), lineWidth: 12)
                                Circle()
                                    .trim(from: 0, to: min(viewModel.performanceIndex / 50, 1.0))
                                    .stroke(Color.green, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                
                                Text("\(Int(min(viewModel.performanceIndex / 50, 1.0) * 100))%")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                            }
                            .frame(width: 80, height: 80)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Core Stats
                    VStack(spacing: 12) {
                        StatBoxView(label: "Points", value: "\(stats.points)", color: .blue)
                        StatBoxView(label: "Rebounds", value: "\(stats.rebounds)", color: .orange)
                        StatBoxView(label: "Assists", value: "\(stats.assists)", color: .green)
                        StatBoxView(label: "Steals", value: "\(stats.steals)", color: .purple)
                        StatBoxView(label: "Blocks", value: "\(stats.blocks)", color: .red)
                    }
                    
                    // Shooting Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Shooting Statistics")
                            .font(.headline)
                        
                        ShootingStatView(
                            label: "Field Goals",
                            made: stats.fieldGoalsMade,
                            attempted: stats.fieldGoalsAttempted,
                            percentage: stats.fieldGoalPercentage
                        )
                        
                        ShootingStatView(
                            label: "3-Pointers",
                            made: stats.threePointMade,
                            attempted: stats.threePointAttempted,
                            percentage: stats.threePointPercentage
                        )
                        
                        ShootingStatView(
                            label: "Free Throws",
                            made: stats.freeThrowMade,
                            attempted: stats.freeThrowAttempted,
                            percentage: stats.freeThrowPercentage
                        )
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Advanced Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Advanced Statistics")
                            .font(.headline)
                        
                        AdvancedStatRow(label: "Minutes Played", value: "\(stats.minutesPlayed)")
                        AdvancedStatRow(label: "Turnovers", value: "\(stats.turnovers)")
                        AdvancedStatRow(label: "Fouls", value: "\(stats.fouls)")
                        AdvancedStatRow(label: "PER", value: String(format: "%.2f", stats.playerEfficiencyRating))
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                } else if viewModel.isLoading {
                    ProgressView()
                }
            }
            .padding()
        }
        .navigationTitle("Player Stats")
        .onAppear {
            viewModel.loadPlayerStats()
        }
    }
}

// MARK: - Stat Box View
struct StatBoxView: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            Spacer()
            Image(systemName: "square.fill")
                .font(.title)
                .foregroundColor(color)
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Shooting Stat View
struct ShootingStatView: View {
    let label: String
    let made: Int
    let attempted: Int
    let percentage: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Text("\(Int(percentage * 100))%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            HStack(spacing: 4) {
                Text("\(made)")
                    .font(.caption)
                    .fontWeight(.semibold)
                Text("-")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(attempted)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                ProgressView(value: percentage)
                    .tint(.green)
            }
        }
        .padding()
        .background(Color(.systemGray5))
        .cornerRadius(8)
    }
}

// MARK: - Advanced Stat Row
struct AdvancedStatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview {
    let samplePlayer = Player(
        id: "player_1",
        name: "LeBron James",
        number: 23,
        position: "Forward",
        stats: PlayerStatistics(
            points: 28,
            rebounds: 9,
            assists: 7,
            turnovers: 2,
            steals: 1,
            blocks: 1,
            fouls: 2,
            fieldGoalsAttempted: 18,
            fieldGoalsMade: 12,
            threePointAttempted: 5,
            threePointMade: 3,
            freeThrowAttempted: 6,
            freeThrowMade: 5,
            minutesPlayed: 36
        )
    )
    
    return NavigationView {
        PlayerStatsView(player: samplePlayer)
    }
}
