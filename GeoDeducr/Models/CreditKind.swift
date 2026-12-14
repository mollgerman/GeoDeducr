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

    /// The small text under a section: what we changed in the files. The Creative Commons
    /// licences ask to say when a work was changed. nil = nothing to say.
    var note: String? {
        switch self {
        case .photos: return "All photos were resized and their metadata was removed."
        case .audio:  return "All recordings were converted to AAC (.m4a), mono. The sound effects were made louder or quieter to match, and the pin drop keeps only the first of three hits."
        case .video:  return "A screen recording of this app. The satellite map in it is © Apple and its data providers (see the map's Legal link)."
        case .data, .fonts: return nil
        }
    }
}
