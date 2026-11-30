/// One city of the Passport together with what the player has achieved there.
/// PassportViewModel builds it from a City (cities.json) and that city's CityStamp (SwiftData), if any.
/// It holds plain values only, so the Passport's views and their previews need no database.
/// Hashable: NavigationLink(value:) and navigationDestination(for:) need it to open City detail.
struct PassportEntry: Identifiable, Hashable {
    let city: City
    let timesFound: Int   // 0 = the city has not been found yet
    let bestScore: Int    // the best round score in this city; 0 while it has not been found

    /// A city appears once in the Passport, so its id identifies the entry too.
    var id: String { city.id }

    var isFound: Bool { timesFound > 0 }

    /// The three letters on the stamp: "PAR" for Paris, "WRO" for Wrocław.
    var code: String { String(city.name.prefix(3)).uppercased() }
}
