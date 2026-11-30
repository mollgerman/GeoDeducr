/// The weather in a city right now, in the form the game uses.
/// WeatherService creates it from Open-Meteo's answer; this model knows nothing about JSON or the network.
struct CurrentWeather {
    let temperatureCelsius: Double   // air temperature 2 m above the ground, in °C
    let weatherCode: Int             // WMO weather code, e.g. 0 = clear sky, 61 = slight rain
}
