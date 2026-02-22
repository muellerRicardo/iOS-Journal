//
//  SheetRouter.swift
//  Diary
//
//  Created by Ricardo Müller on 11.02.26.
//

/// Defines all possible modal sheets that can be presented from the main UI.
/// Used together with `.sheet(item:)` in `ContentView` to route between different sheet types in a type-safe way.
enum ActiveSheet: Identifiable {
    
    /// Entry editor sheet.
    case entry(EntryType)
    
    /// Calendar selection sheet.
    case calendar

    /// Required for `Identifiable` conformance.
    /// Enables usage in `.sheet(item:)`.
    var id: String {
        switch self {
        case .entry(let type): return "entry-\(type.rawValue)"
        case .calendar: return "calendar"
        }
    }
}
