//
//  DiaryDataHandler.swift
//  Diary
//
//  Created by Ricardo Müller on 06.02.26.
//

import Foundation
import SwiftData

/// Data access layer for `DiaryData` using SwiftData.
/// `@MainActor` to ensure thread-safe access to `ModelContext` and UI-consistent state updates.
@MainActor
final class DiaryDataHandler {
    private let cal = Calendar.current
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    // --- WRITE ---
    
    /// Creates a new entry.
    func writeEntry(type: EntryType, location: String?, text: String) throws {
        let entry = DiaryData(
            text: text,
            location: location,
            type: type
        )
        context.insert(entry)
        
        try context.save()
    }
    
    // --- DELETE ---
    
    /// Deletes a given entry
    func delete(entry: DiaryData) throws {
        context.delete(entry)
        
        try context.save()
    }
    
    // --- READ ---
    
    /// Returns all entries of a given `EntryType` and `Date`
    func readType(type: EntryType, for day: Date) -> [DiaryData] {
        let start = cal.startOfDay(for: day)
        let end = cal.date(byAdding: .day, value: 1, to: start)!

        let typeToFetch = type.rawValue

        let descriptor = FetchDescriptor<DiaryData>(
            predicate: #Predicate { entry in
                entry.timestamp >= start &&
                entry.timestamp < end &&
                entry.typeRaw == typeToFetch
            },
            sortBy: [SortDescriptor(\DiaryData.timestamp, order: .forward)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("Failed to read:", error)
            return []
        }
    }
    
    /// Returns a list of days which contain at least one entry.
    /// Days are returned in reverse chronological order (newest first).
    ///
    ///  - Parameter startDate: Optional lower bound for filtering.
    ///  If `nil`, all available days are returned.
    ///  If provided, only days from `startDate` up to today are included.
    func readAvailableDays(since startDate: Date? = nil) -> [Date] {
        let descriptor: FetchDescriptor<DiaryData>

        if let startDate {
            descriptor = FetchDescriptor<DiaryData>(
                predicate: #Predicate { $0.timestamp >= startDate },
                sortBy: [SortDescriptor(\DiaryData.timestamp, order: .reverse)]
            )
        } else {
            descriptor = FetchDescriptor<DiaryData>(
                sortBy: [SortDescriptor(\DiaryData.timestamp, order: .reverse)]
            )
        }

        let entries = (try? context.fetch(descriptor)) ?? []
        var seen = Set<Date>()
        var days: [Date] = []

        for e in entries {
            let d = cal.startOfDay(for: e.timestamp)
            if !seen.contains(d) {
                seen.insert(d)
                days.append(d)
            }
        }
        return days
    }
}
