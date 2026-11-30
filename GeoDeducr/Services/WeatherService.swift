import Foundation
import OSLog

/// Downloads the current weather of a place from the free Open-Meteo API (no key needed).
/// API documentation: https://open-meteo.com/en/docs
/// One job only: build the address, download, check the answer, decode the JSON.
struct WeatherService {
    enum LoadError: Error {
        case invalidURL        // the address could not be built
        case invalidResponse   // the answer is not an HTTP answer
        case badStatus(Int)    // the server answered with an error code, e.g. 400
    }

    /// The part of Open-Meteo's JSON that we read:
    /// { "current": { "temperature_2m": 1.3, "weather_code": 3, ... }, ... }
    private struct Response: Decodable {
        let current: Current

        struct Current: Decodable {
            let temperature: Double   // °C is Open-Meteo's default unit
            let weatherCode: Int

            // The names in the JSON differ from our property names.
            enum CodingKeys: String, CodingKey {
                case temperature = "temperature_2m"
                case weatherCode = "weather_code"
            }
        }
    }

    // The service's own logger, built like the ones in Utils/Logger+App.swift.
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "GeoDeducr",
        category: "Weather"
    )

    private static let endpoint = "https://api.open-meteo.com/v1/forecast"   // HTTPS only

    /// The temperature and weather code at the given coordinates, right now.
    func currentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        do {
            let url = try makeURL(latitude: latitude, longitude: longitude)

            // await: this function pauses while URLSession downloads, so the main thread stays free for the UI.
            let (data, response) = try await URLSession.shared.data(from: url)

            // A download can "succeed" with an error page, so check the HTTP status code (2xx = OK).
            guard let httpResponse = response as? HTTPURLResponse else {
                throw LoadError.invalidResponse
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                throw LoadError.badStatus(httpResponse.statusCode)
            }

            let decoded = try JSONDecoder().decode(Response.self, from: data)
            return CurrentWeather(
                temperatureCelsius: decoded.current.temperature,
                weatherCode: decoded.current.weatherCode
            )
        } catch {
            // Log every failure (no internet, bad status, unexpected JSON), then pass it on to the caller.
            Self.logger.error("Loading the weather failed: \(String(describing: error))")
            throw error
        }
    }

    /// e.g. https://api.open-meteo.com/v1/forecast?latitude=51.11&longitude=17.03&current=temperature_2m,weather_code
    private func makeURL(latitude: Double, longitude: Double) throws -> URL {
        guard var components = URLComponents(string: Self.endpoint) else {
            throw LoadError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code")
        ]
        guard let url = components.url else {
            throw LoadError.invalidURL
        }
        return url
    }
}
