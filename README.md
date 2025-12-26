# 🏀 Live Game Statistics Engine

A real-time sports game statistics application for iOS with advanced analytics, predictions, and live data streaming.

## Features

✅ **Real-time Updates** - WebSocket streaming for live play-by-play data  
✅ **Advanced Analytics** - Win probability, player efficiency ratings, team metrics  
✅ **Predictive Models** - Game outcome and player performance forecasting  
✅ **Offline Support** - Local caching with Core Data  
✅ **MVVM Architecture** - Clean, testable, reactive code  
✅ **Professional UI** - SwiftUI dashboard with interactive features

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         UI LAYER                            │
│  ┌──────────────┬──────────────┬──────────────────────────┐ │
│  │ ContentView  │GameDetailView│  PlayerStatsView        │ │
│  └──────────────┴──────────────┴──────────────────────────┘ │
└────────────────────────┬────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────┐
│              STATE MANAGEMENT (Combine)                     │
│  ┌──────────────┬──────────────┬──────────────────────────┐ │
│  │GameListVM    │GameDetailVM  │PlayerStatsVM            │ │
│  └──────────────┴──────────────┴──────────────────────────┘ │
└────────────────────────┬────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────┐
│                   BUSINESS LOGIC                            │
│  ┌──────────────────────────────────────────────────────┐  │
│  │   AnalyticsEngine - Win Probability, PER, Trends    │  │
│  │   PredictionModel - Game & Player Predictions       │  │
│  └──────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────┐
│                   DATA LAYER                                │
│  ┌──────────────┬──────────────┬──────────────────────────┐ │
│  │ APIClient    │CoreDataMgr   │Models (Codable)         │ │
│  │(REST+WS)     │(Persistence) │(Domain Objects)         │ │
│  └──────────────┴──────────────┴──────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## Project Structure

```
swift-ios-project/
├── Models/
│   └── Game.swift                     # Domain models
├── Network/
│   └── APIClient.swift               # REST + WebSocket
├── Analytics/
│   └── AnalyticsEngine.swift         # Statistical algorithms
├── ViewModels/
│   └── GameViewModels.swift          # MVVM + Combine
├── Views/
│   ├── ContentView.swift             # Game list
│   ├── GameDetailView.swift          # Game dashboard
│   └── PlayerStatsView.swift         # Player analytics
├── Persistence/
│   └── CoreDataManager.swift         # Local caching
├── ML/
│   └── PredictionModel.swift         # ML models
├── Tests/
│   └── GameStatisticsTests.swift     # Unit tests
├── Configuration.swift               # Constants
├── GameStatisticsApp.swift           # App entry point
└── Info.plist                         # App config
```

## Components

### Models (`Models/Game.swift`)
Domain objects: Game, Team, Player, Play, Statistics with Codable support.

### Network (`Network/APIClient.swift`)
- REST API endpoints (games, players, teams)
- WebSocket for real-time streaming
- Error handling & automatic retry

### Analytics (`Analytics/AnalyticsEngine.swift`)
Core algorithms:
- **Win Probability**: Logistic regression model
- **Player Efficiency Rating**: Advanced metric calculation
- **Team Efficiency**: Per-100-possession analysis
- **Momentum Analysis**: Trend detection with moving windows

### State Management (`ViewModels/GameViewModels.swift`)
MVVM with Combine:
- GameListViewModel - Auto-refresh game list
- GameDetailViewModel - Real-time updates & WebSocket
- PlayerStatsViewModel - Individual player tracking

### Views (`Views/`)
- **ContentView**: Master list with status indicators
- **GameDetailView**: Multi-tab dashboard
- **PlayerStatsView**: Player performance metrics

### Persistence (`Persistence/CoreDataManager.swift`)
Core Data stack with caching for games, plays, and predictions.

### ML (`ML/PredictionModel.swift`)
Game outcome and player performance predictions.

## Technologies

- **SwiftUI** - Declarative UI
- **Combine** - Reactive programming
- **URLSession** - REST & WebSocket
- **Core Data** - Local persistence
- **Codable** - JSON serialization
- **XCTest** - Unit testing

## Getting Started

### 1. Open Project
```bash
open /Users/theomthakur/Documents/Projects/swift-ios-project/GameStatistics.xcodeproj
```

### 2. Build & Run
- Select device/simulator from Xcode
- Press `Cmd+R` or Product → Run

### 3. Configure (Optional)
Update API endpoints in `Configuration.swift`:
```swift
static let apiBaseURL = "your-api-url"
static let webSocketURL = "wss://your-api-url"
```

## API Integration

### Development (Mock Data)
The app works with mock data by default. Customize in `APIClient.swift`.

### Production (Real API)
Configure endpoints in `Configuration.swift`.

## Testing

Run tests in Xcode:
```bash
Cmd+U  # All tests
```

## Performance

- API Response: < 500ms
- WebSocket Latency: < 100ms
- UI Frame Rate: 60fps
- Memory Usage: < 200MB

## Requirements

- Xcode 14+
- Swift 5.7+
- iOS 16.0+

## License

MIT

---