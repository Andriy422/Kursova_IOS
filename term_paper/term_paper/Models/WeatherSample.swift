import Foundation

struct WeatherSample: Decodable, Hashable {
    let airTemperature: Double?
    let trackTemperature: Double?
    let humidity: Double?
    let windSpeed: Double?
    let isRaining: Bool

    private enum CodingKeys: String, CodingKey {
        case airTemperature, trackTemperature, humidity, windSpeed, rainfall
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        airTemperature = try container.decodeIfPresent(Double.self, forKey: .airTemperature)
        trackTemperature = try container.decodeIfPresent(Double.self, forKey: .trackTemperature)
        humidity = try container.decodeIfPresent(Double.self, forKey: .humidity)
        windSpeed = try container.decodeIfPresent(Double.self, forKey: .windSpeed)

        if let flag = try? container.decode(Bool.self, forKey: .rainfall) {
            isRaining = flag
        } else if let value = try? container.decode(Double.self, forKey: .rainfall) {
            isRaining = value > 0
        } else {
            isRaining = false
        }
    }
}
