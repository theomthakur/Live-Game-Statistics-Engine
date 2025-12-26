import SwiftUI

// MARK: - Main App View
struct ContentView: View {
    @StateObject var viewModel = GameListViewModel()
    @State private var selectedGame: Game?
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading && viewModel.games.isEmpty {
                    ProgressView()
                } else if viewModel.games.isEmpty {
                    VStack {
                        Image(systemName: "calendar.badge.clock")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        Text("No Live Games")
                            .font(.headline)
                            .padding(.top)
                        Text("Check back later for live games")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                } else {
                    List {
                        ForEach(viewModel.games) { game in
                            NavigationLink(destination: GameDetailView(game: game)) {
                                GameRowView(game: game)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Live Games")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { viewModel.fetchLiveGames() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                viewModel.fetchLiveGames()
                viewModel.startAutoRefresh(interval: 5.0)
            }
            .onDisappear {
                viewModel.stopAutoRefresh()
            }
            .alert("Error", isPresented: .constant(viewModel.error != nil)) {
                Button("OK") { viewModel.error = nil }
            } message: {
                Text(viewModel.error?.errorDescription ?? "Unknown error")
            }
        }
    }
}

// MARK: - Game Row View
struct GameRowView: View {
    let game: Game
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(game.homeTeam.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text(game.homeTeam.abbreviation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(game.homeScore)")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text(game.awayTeam.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text(game.awayTeam.abbreviation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(game.awayScore)")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            HStack {
                StatusBadge(status: game.status)
                Spacer()
                Text("Q\(game.quarter)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let status: Game.GameStatus
    
    var backgroundColor: Color {
        switch status {
        case .live, .halftime:
            return .green
        case .scheduled:
            return .blue
        case .finished:
            return .gray
        case .postponed:
            return .orange
        }
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(backgroundColor)
                .frame(width: 8, height: 8)
            Text(status.rawValue.capitalized)
                .font(.caption)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(backgroundColor.opacity(0.2))
        .cornerRadius(4)
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
