//
//  DateSelectionView.swift
//  Diary
//
//  Created by Ricardo Müller on 09.02.26.
//

import SwiftUI

/// Sheet content for selecting a day to display in the diary.
/// Shows a month grid and allows selecting today or any past day that has at least one entry.
/// Future days are visible but disabled (greyed out).
struct DateSelectionView: View {
    
    /// Dismiss action for closing the sheet.
    @Environment(\.dismiss) private var dismiss
    
    /// Binding to the currently selected day.
    @Binding var selectedDay: Date
    
    /// Days that contain at least one diary entry.
    let availableDays: [Date]
    
    /// Callback executed after a day was selected.
    let onSelect: (Date) -> Void

    /// Calendar used for all date calculations.
    private let cal = Calendar.current
    
    /// Month currently shown in the calendar grid.
    @State private var monthAnchor: Date = Date()

    /// Normalized set of `availableDays` for fast lookup in the grid.
    private var availableSet: Set<Date> {
        Set(availableDays.map { cal.startOfDay(for: $0) })
    }

    /// Today normalized to start-of-day.
    private var today: Date {
        cal.startOfDay(for: Date())
    }
    
    /// Start of the current real-world month.
    /// Used to prevent navigating into the future.
    private var currentMonthStart: Date {
        cal.date(from: cal.dateComponents([.year, .month], from: Date()))!
    }
    
    /// Start of the month currently shown.
    private var anchorMonthStart: Date {
        cal.date(from: cal.dateComponents([.year, .month], from: monthAnchor))!
    }

    /// Whether the user is allowed to navigate to the next month.
    /// Disabled when the displayed month is already the current month.
    private var canGoNextMonth: Bool {
        anchorMonthStart < currentMonthStart
    }

    var body: some View {
        VStack(spacing: 12) {
            header
            weekdayHeader
            monthGrid

            Spacer()
        }
        .padding()
        .onAppear {
            monthAnchor = selectedDay
        }
    }
    
    private var header: some View {
        HStack {
            Button {
                monthAnchor = cal.date(byAdding: .month, value: -1, to: monthAnchor)!
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title)
            }

            Spacer()

            Text(monthTitle(monthAnchor))
                .font(.title)

            Spacer()

            Button {
                monthAnchor = cal.date(byAdding: .month, value: 1, to: monthAnchor)!
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title)
            }
            .disabled(!canGoNextMonth)
            .opacity(canGoNextMonth ? 1 : 0.35)
        }
    }
    
    private var weekdayHeader: some View {
        let symbols = cal.veryShortStandaloneWeekdaySymbols
        return HStack {
            ForEach(symbols, id: \.self) { s in
                Text(s)
                    .frame(maxWidth: .infinity)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var monthGrid: some View {
        let cells = makeMonthCells(for: monthAnchor)

        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                dayCell(cell)
            }
        }
        .padding(.top, 6)
    }

    private func dayCell(_ cell: Date?) -> some View {
        Group {
            if let day = cell {
                let d = cal.startOfDay(for: day)

                let isToday = cal.isDate(d, inSameDayAs: today)
                let isSelected = cal.isDate(d, inSameDayAs: cal.startOfDay(for: selectedDay))
                let isFuture = d > today
                let hasEntry = availableSet.contains(d)

                let selectable = !isFuture && (hasEntry || isToday)

                Text("\(cal.component(.day, from: d))")
                    .frame(maxWidth: .infinity, minHeight: 38)
                    .foregroundStyle(textColor(isSelected: isSelected, isFuture: isFuture))
                    .background {
                        ZStack {
                            if selectable && !isSelected {
                                       Circle()
                                           .stroke(Color.primary, lineWidth: 1.5)
                                           .frame(width: 34, height: 34)
                           }

                           // 2) Filled circle für selected (muss oben liegen)
                           if isSelected {
                               Circle()
                                   .fill(Color.primary)
                                   .frame(width: 34, height: 34)
                           }
                        }
                    }
                    .opacity(isFuture ? 0.35 : 1.0)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard selectable else { return }
                        selectedDay = d
                        onSelect(d)
                        dismiss()
                    }
            } else {
                Color.clear.frame(minHeight: 38)
            }
        }
    }

    private func textColor(isSelected: Bool, isFuture: Bool) -> Color {
        if isSelected {
            return .white
        }

        if isFuture {
            return .gray
        }

        return .primary
    }

    private func monthTitle(_ date: Date) -> String {
        date.formatted(
            .dateTime
                .locale(Locale(identifier: "de_DE"))
                .month(.wide)
                .year()
        )
    }

    private func makeMonthCells(for date: Date) -> [Date?] {
        let startOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: date))!
        let range = cal.range(of: .day, in: .month, for: startOfMonth)!
        let daysCount = range.count

        let weekdayOfFirst = cal.component(.weekday, from: startOfMonth)
        let firstWeekday = cal.firstWeekday
        let leadingEmpty = (weekdayOfFirst - firstWeekday + 7) % 7

        var result: [Date?] = Array(repeating: nil, count: leadingEmpty)
        result += (0..<daysCount).map { cal.date(byAdding: .day, value: $0, to: startOfMonth)! }

        while result.count % 7 != 0 { result.append(nil) }
        return result
    }
}

#Preview {
    DateSelectionView(
        selectedDay: .constant(Calendar.current.startOfDay(for: Date())),
        availableDays: [
            Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
            Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        ],
        onSelect: { _ in }
    )
}
