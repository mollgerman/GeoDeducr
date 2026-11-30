/// Turns the weather into the text of the live clue.
/// No networking here, only values in and a String out, so it is easy to unit-test.
extension CurrentWeather {
    /// The live clue, e.g. "It's 14°C and cloudy. Local time is 15:40."
    /// Without weather (still loading, or the download failed) it is only "Local time is 15:40."
    /// - Parameter localTime: the city's clock time, already formatted, e.g. "15:40".
    static func liveClueText(weather: CurrentWeather?, localTime: String) -> String {
        let timeSentence = "Local time is \(localTime)."

        // No weather, or a temperature that is not a normal number: show the time only.
        guard let weather, let degrees = weather.roundedTemperature else {
            return timeSentence
        }

        if let condition = weather.conditionWord {
            return "It's \(degrees)°C and \(condition). \(timeSentence)"
        } else {
            return "It's \(degrees)°C. \(timeSentence)"   // a weather code we don't know
        }
    }

    /// The temperature as a whole number: 13.6 → 14, -0.4 → 0.
    /// rounded() is "schoolbook" rounding; Int(exactly:) gives nil instead of crashing
    /// when the value cannot be an Int (far too big, or not a number).
    private var roundedTemperature: Int? {
        Int(exactly: temperatureCelsius.rounded())
    }

    /// A short word for the WMO weather code, from the table "WMO Weather interpretation codes (WW)"
    /// in Open-Meteo's documentation. Similar codes share one word; nil = the code is not in the table.
    private var conditionWord: String? {
        switch weatherCode {
        case 0:                  return "clear"           // clear sky
        case 1:                  return "mostly clear"    // mainly clear
        case 2:                  return "partly cloudy"
        case 3:                  return "cloudy"          // overcast
        case 45, 48:             return "foggy"           // fog, depositing rime fog
        case 51, 53, 55, 56, 57: return "drizzling"       // drizzle, freezing drizzle
        case 61, 63, 65, 66, 67: return "raining"         // rain, freezing rain
        case 71, 73, 75, 77:     return "snowing"         // snowfall, snow grains
        case 80, 81, 82:         return "raining"         // rain showers
        case 85, 86:             return "snowing"         // snow showers
        case 95, 96, 97, 99:     return "stormy"          // thunderstorm, also with hail
        default:                 return nil
        }
    }
}
