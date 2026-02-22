//
//  ContentView.swift
//  Diary
//
//  Created by Ricardo Müller on 06.02.26.
//

import SwiftUI

/// Top-level paged container for the diary.
struct ContentView: View {
    
    /// ViewModel handling the data for the UI.
    @ObservedObject var vm: ContentViewModel
    
    /// State to trigger sheets
    @State private var activeSheet: ActiveSheet?

    var body: some View {

        TabView(
            selection: Binding(
                get: { vm.selectedDay },
                set: { vm.selectDay($0) }
            )
        ) {
            ForEach(vm.pageDays, id: \.self) { day in
                DayView(
                    day: day,
                    vm: vm,
                    activeSheet: $activeSheet
                )
                .tag(day)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .entry(let type):
                EntrySheetView(type: type) { text, location in
                    // Errors just get ignored for now
                    try? vm.saveThought(thought: text, location: location)
                }

            case .calendar:
                DateSelectionView(
                    selectedDay: Binding(
                        get: { vm.selectedDay },
                        set: { vm.selectDay($0) }
                    ),
                    availableDays: vm.availableDays,
                    onSelect: { date in vm.selectDay(date) }
                )
            }
        }
    }
}
