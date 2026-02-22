//
//  ContentViewModel.swift
//  Diary
//
//  Created by Ricardo Müller on 07.02.26.
//

import Foundation
import Combine

/// ViewModel for the diary UI.
/// Manages the current UI state and coordinates data access via `DiaryDataHandler`.
/// Runs on the `@MainActor` because it publishes UI-bound state
@MainActor
final class ContentViewModel: ObservableObject {
    
    /// The day currently displayed in the UI (normalized to start of day)..
    @Published private(set) var selectedDay: Date
    
    /// All thought entries for the selected day.
    @Published private(set) var thoughts: [DiaryData]
    
    /// All days that contain at least one entry.
    @Published private(set) var availableDays: [Date]
    
    /// Optional confirmation alert configuration for the UI.
    @Published var confirmAlert: ConfirmAlert?
    
    /// Data access layer for reading/writing diary entries.
    private let handler: DiaryDataHandler
    
    /// Calendar used for day calculations.
    private let calendar: Calendar
    
    /// availableDays as a set for fast membership checks.
    private var availableDaysSet: Set<Date>
    
    /// True if the currently selected day is today.
    var isToday: Bool {
        calendar.isDateInToday(selectedDay)
    }
    
    /// Days shown in the page swipe UI.
    var pageDays: [Date] {
        let today = calendar.startOfDay(for: Date())
        let base = availableDaysSet.contains(today) ? availableDays : ([today] + availableDays)
        return base.sorted(by: <)
    }
    
    init(handler: DiaryDataHandler, calendar: Calendar = .current) {
        self.handler = handler
        self.calendar = calendar
        
        let today = calendar.startOfDay(for: Date())
        selectedDay = today
        
        self.thoughts = []
        self.availableDays = []
        self.availableDaysSet = []
        
         self.refreshIndex()
         self.loadSelectedDay()
    }
    
    // --- read data ---
    
    /// Refreshes the list of days that contain at least one entry.
    func refreshIndex() {
        let days = handler.readAvailableDays()
        self.availableDays = days
        self.availableDaysSet = Set(days)
    }
    
    /// Loads all entries for the currently selected day.
    func loadSelectedDay() {
        self.thoughts = handler.readType(type: .thought, for: selectedDay)
    }
    
    // --- write data ---
    
    /// Saves a new entry for “now” and refreshes the current day view.
    func saveThought(thought: String, location: String?) throws {
        try handler.writeEntry(type: EntryType.thought, location: location, text: thought)
        refreshIndex()
        loadSelectedDay()
    }
    
    /// Selects a new day and loads its entries.
    /// Used by `DateSelectionView` and the paged swipe UI.
    func selectDay(_ date: Date) {
        selectedDay = calendar.startOfDay(for: date)
        loadSelectedDay()
    }
    
    /// Returns all thought entries for a specific day.
    /// Used by `DayView` when rendering pages.
    func thoughts(for day: Date) -> [DiaryData] {
        handler.readType(type: .thought, for: day)
    }
    
    // --- Helpers ---

    /// True if the given day is today.
    func isToday(_ day: Date) -> Bool {
        calendar.isDateInToday(day)
    }
}
