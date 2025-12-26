import Foundation
import Combine

// MARK: - APIClient
class APIClient: NSObject, URLSessionWebSocketDelegate {
    static let shared = APIClient()
    
    private let session: URLSession
    private var webSocket: URLSessionWebSocket?
    private let baseURL = "https://api.example.com"
    
    override init() {
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 30
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - REST API Methods
    
    func fetchLiveGames() -> AnyPublisher<[Game], APIError> {
        let endpoint = "\(baseURL)/games/live"
        
        return session.dataTaskPublisher(for: URL(string: endpoint)!)
            .mapError { _ in APIError.networkError }
            .map(\.data)
            .decode(type: [Game].self, decoder: JSONDecoder())
            .mapError { _ in APIError.decodingError }
            .eraseToAnyPublisher()
    }
    
    func fetchGameDetails(gameId: String) -> AnyPublisher<Game, APIError> {
        let endpoint = "\(baseURL)/games/\(gameId)"
        
        return session.dataTaskPublisher(for: URL(string: endpoint)!)
            .mapError { _ in APIError.networkError }
            .map(\.data)
            .decode(type: Game.self, decoder: JSONDecoder())
            .mapError { _ in APIError.decodingError }
            .eraseToAnyPublisher()
    }
    
    func fetchPlayerStats(playerId: String) -> AnyPublisher<PlayerStatistics, APIError> {
        let endpoint = "\(baseURL)/players/\(playerId)/stats"
        
        return session.dataTaskPublisher(for: URL(string: endpoint)!)
            .mapError { _ in APIError.networkError }
            .map(\.data)
            .decode(type: PlayerStatistics.self, decoder: JSONDecoder())
            .mapError { _ in APIError.decodingError }
            .eraseToAnyPublisher()
    }
    
    func fetchTeamStats(teamId: String) -> AnyPublisher<TeamStatistics, APIError> {
        let endpoint = "\(baseURL)/teams/\(teamId)/stats"
        
        return session.dataTaskPublisher(for: URL(string: endpoint)!)
            .mapError { _ in APIError.networkError }
            .map(\.data)
            .decode(type: TeamStatistics.self, decoder: JSONDecoder())
            .mapError { _ in APIError.decodingError }
            .eraseToAnyPublisher()
    }
    
    // MARK: - WebSocket Methods
    
    func connectToLiveStream(gameId: String) -> AnyPublisher<Play, APIError> {
        return Future { [weak self] promise in
            guard let self = self else { return }
            
            let wsURL = URL(string: "wss://api.example.com/games/\(gameId)/live")!
            self.webSocket = URLSessionWebSocket(url: wsURL, protocols: [])
            self.webSocket?.delegate = self
            
            self.receiveMessage { result in
                switch result {
                case .success(let play):
                    promise(.success(play))
                case .failure(let error):
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func receiveMessage(completion: @escaping (Result<Play, APIError>) -> Void) {
        webSocket?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let jsonString):
                    if let data = jsonString.data(using: .utf8),
                       let play = try? JSONDecoder().decode(Play.self, from: data) {
                        completion(.success(play))
                    } else {
                        completion(.failure(.decodingError))
                    }
                    // Recursively receive next message
                    self?.receiveMessage(completion: completion)
                case .data(let data):
                    if let play = try? JSONDecoder().decode(Play.self, from: data) {
                        completion(.success(play))
                    } else {
                        completion(.failure(.decodingError))
                    }
                    self?.receiveMessage(completion: completion)
                @unknown default:
                    completion(.failure(.networkError))
                }
            case .failure:
                completion(.failure(.networkError))
            }
        }
    }
    
    func closeConnection() {
        webSocket?.cancel(with: .goingAway, reason: nil)
        webSocket = nil
    }
    
    // MARK: - URLSessionWebSocketDelegate
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocket, didOpenWithProtocol protocol: String?) {
        print("WebSocket connected")
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocket, didCloseWith closeCode: URLSessionWebSocket.CloseCode, reason: Data?) {
        print("WebSocket disconnected")
    }
}

// MARK: - Error Handling
enum APIError: LocalizedError {
    case networkError
    case decodingError
    case invalidURL
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Network request failed"
        case .decodingError:
            return "Failed to decode response"
        case .invalidURL:
            return "Invalid URL"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}
