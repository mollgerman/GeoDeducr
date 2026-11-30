import Foundation

/// One thing in the app that somebody else made (data, a font, a photo, a sound, a video),
/// with the four facts lecture W3 asks for: Title, Author, Source, License (TASL).
/// The full list is in Credit+All.swift; docs/CREDITS.md is the same list with download dates.
struct Credit: Identifiable {
    let id = UUID()          // Identifiable: ForEach needs a unique id for each row
    let kind: CreditKind     // which section of the Acknowledgements list it belongs to
    let title: String        // what it is
    let author: String       // who made it
    let license: String      // the licence's name, e.g. "CC BY 4.0"
    let sourceName: String   // the text of the link, e.g. "Google Fonts"
    let sourceURL: String    // where it comes from; CreditRow turns this text into a URL
}
