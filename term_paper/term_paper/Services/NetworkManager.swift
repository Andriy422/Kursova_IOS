import Foundation
//HTTP-клієнт для роботи з OpenF1 API на базі URLSession та Swift Concurrency.
final class NetworkManager {
    static let shared = NetworkManager()

    private let baseURL = "https://api.openf1.org/v1"

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601             
        return decoder
    }()

    func fetch<T: Decodable>(_ endpoint: String, query: [String: String] = [:]) async throws -> [T] {
        var components = URLComponents(string: "\(baseURL)/\(endpoint)")!
        components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }

        let (data, response) = try await URLSession.shared.data(from: components.url!)

        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        //повертає 404, коли для нової сесії або сезону ще немає записів — трактуємо це як порожній список
        if http.statusCode == 404 { return [] }
        guard (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try decoder.decode([T].self, from: data)
    }
}
