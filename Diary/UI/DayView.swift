//
//  DayView.swift
//  Diary
//
//  Created by Ricardo Müller on 13.02.26.
//

import SwiftUI

/// Renders the content of a single diary day.
/// Extracted from `ContentView` to keep the paged `TabView` clean and modular.
struct DayView: View {

    /// The day this page represents.
    let day: Date
    
    /// Shared ViewModel providing data access and navigation actions.
    @ObservedObject var vm: ContentViewModel
    
    /// Controls which sheet is currently presented
    @Binding var activeSheet: ActiveSheet?

    var body: some View {
        
        let thoughts = vm.thoughts(for: day)
        let isToday = vm.isToday(day)
        
        ScrollView {
            VStack(spacing: 32) {
                
                // --- Header ---
                HStack(alignment: .center) {
                    if isToday {
                        Text("Heute").font(.largeTitle)
                    } else {
                        Text(vm.selectedDay.formatted(
                                .dateTime
                                    .locale(Locale(identifier: "de_DE"))
                                    .weekday(.wide)
                                    .day()
                                    .month(.wide)
                                    .year()
                            )
                        )
                    }
                    
                    Spacer()
                    
                    HStack{
                        Button {
                            activeSheet = .calendar
                        } label: {
                            Image(systemName: "calendar")
                                .padding(10)
                                .imageScale(.large)
                                .foregroundStyle(.primary)
                                .tint(.primary)
                        }
                        .background(.ultraThinMaterial, in: Circle())
                    }
                }.padding(.horizontal)
                
                // ---- Entries ----
                VStack{
                    VStack(alignment: .leading, spacing: 12) {
                        if vm.thoughts.isEmpty {
                            Text("Noch keinen Gedanke für heute")
                        } else {
                            ForEach (thoughts, id: \.id) { t in
                                VStack {
                                    HStack{
                                        Text(t.timestamp.formatted(.dateTime.hour().minute()))
                                            if let location = t.location, !location.isEmpty {
                                                Text("• \(location)")
                                            }
                                            Spacer()
                                    }
                                    Text(t.text).frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                    }
                    if isToday {
                        Button{
                            activeSheet = .entry(.thought)
                        } label: {
                            Label("Hinzufügen", systemImage: "pencil")
                                .font(.headline)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .tint(.black)
                            
                        }.background(.ultraThinMaterial, in: Capsule())
                    }
                    
                }.padding(.horizontal)
                
                Spacer()
            }
        }
    }
}
