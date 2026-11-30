/// Every credit shown under Settings → Acknowledgements.
/// A new photo, sound or video = one more Credit(...) in this array (and one more row in docs/CREDITS.md).
/// The order inside a kind is the order on screen.
extension Credit {
    static let all: [Credit] = [
        // Map and weather data
        Credit(kind: .data,
               title: "Country borders (Admin 0 – Countries, 1:110m)",
               author: "Natural Earth",
               license: "Public domain",
               sourceName: "naturalearthdata.com",
               sourceURL: "https://www.naturalearthdata.com"),
        // Open-Meteo's licence asks for exactly this link text next to its data.
        Credit(kind: .data,
               title: "Live weather in the first clue (temperature rounded, weather code shown as a word)",
               author: "Open-Meteo.com",
               license: "CC BY 4.0",
               sourceName: "Weather data by Open-Meteo.com",
               sourceURL: "https://open-meteo.com/"),

        // Fonts
        Credit(kind: .fonts,
               title: "Nunito",
               author: "Vernon Adams, Cyreal, Jacques Le Bailly",
               license: "SIL Open Font License 1.1",
               sourceName: "Google Fonts",
               sourceURL: "https://fonts.google.com/specimen/Nunito"),
        Credit(kind: .fonts,
               title: "Luckiest Guy",
               author: "Astigmatic",
               license: "Apache License 2.0",
               sourceName: "Google Fonts",
               sourceURL: "https://fonts.google.com/specimen/Luckiest+Guy"),   // a comma after the last item is allowed

        // Photos (kind: .photos), sounds (kind: .audio) and the tutorial video (kind: .video) go here.
    ]
}
