/// The groups of credits on the Acknowledgements screen. Each kind is one section of the list.
enum CreditKind: CaseIterable, Identifiable {
    case data, fonts, photos, audio, video   // this order = the order of the sections on screen

    // Identifiable: ForEach needs a unique id for each item; an enum case is its own id
    var id: Self { self }

    /// The section header.
    var title: String {
        switch self {
        case .data:   return "Map and weather data"
        case .fonts:  return "Fonts"
        case .photos: return "Photos"
        case .audio:  return "Sounds"
        case .video:  return "Video"
        }
    }
}
