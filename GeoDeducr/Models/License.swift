/// The licences of the things other people made for this app.
/// Lecture W3 (TASL) asks for the licence's name and a link to it: the raw value is the name, `address` the link.
enum License: String {
    case publicDomain = "Public domain"
    case cc0 = "CC0 1.0"
    case ccBy2 = "CC BY 2.0"
    case ccBy25 = "CC BY 2.5"
    case ccBy3 = "CC BY 3.0"
    case ccBy4 = "CC BY 4.0"
    case ccBySA2 = "CC BY-SA 2.0"
    case ccBySA25 = "CC BY-SA 2.5"
    case ccBySA3 = "CC BY-SA 3.0"
    case ccBySA3DE = "CC BY-SA 3.0 DE"
    case ccBySA3PL = "CC BY-SA 3.0 PL"
    case ccBySA4 = "CC BY-SA 4.0"
    case openFont = "SIL Open Font License 1.1"
    case apache2 = "Apache License 2.0"
    /// Made by the app's author (the tutorial video): covered by the project's MIT licence.
    case ownWork = "Own work (MIT)"

    /// The page with the licence's text.
    var address: String {
        switch self {
        case .publicDomain: return "https://creativecommons.org/publicdomain/mark/1.0/"
        case .cc0:          return "https://creativecommons.org/publicdomain/zero/1.0/"
        case .ccBy2:        return "https://creativecommons.org/licenses/by/2.0/"
        case .ccBy25:       return "https://creativecommons.org/licenses/by/2.5/"
        case .ccBy3:        return "https://creativecommons.org/licenses/by/3.0/"
        case .ccBy4:        return "https://creativecommons.org/licenses/by/4.0/"
        case .ccBySA2:      return "https://creativecommons.org/licenses/by-sa/2.0/"
        case .ccBySA25:     return "https://creativecommons.org/licenses/by-sa/2.5/"
        case .ccBySA3:      return "https://creativecommons.org/licenses/by-sa/3.0/"
        case .ccBySA3DE:    return "https://creativecommons.org/licenses/by-sa/3.0/de/"
        case .ccBySA3PL:    return "https://creativecommons.org/licenses/by-sa/3.0/pl/"
        case .ccBySA4:      return "https://creativecommons.org/licenses/by-sa/4.0/"
        case .openFont:     return "https://openfontlicense.org"
        case .apache2:      return "https://www.apache.org/licenses/LICENSE-2.0"
        case .ownWork:      return "https://github.com/mollgerman/GeoDeducr/blob/main/LICENSE"
        }
    }
}
