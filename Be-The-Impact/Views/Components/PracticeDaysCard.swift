//
//  PracticeDaysCard.swift
//  Be-The-Impact
//

import SwiftUI

/// Seven day buttons. The number of chosen days is the weekly goal.
struct PracticeDaysCard: View {
    /// Weekday numbers, where 1 is Sunday.
    let selection: Set<Int>
    let goal: Int
    let onToggle: (Int) -> Void

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .footnote) private var circle = 36

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Practice days")
                    .font(.headline)
                    .foregroundStyle(Color.ink)
                    .accessibilityAddTraits(.isHeader)
                Group {
                    if goal == 0 {
                        Text("Pick one or more days.")
                    } else {
                        Text("Weekly goal: \(goal) days")
                    }
                }
                .font(.footnote)
                .foregroundStyle(Color.mutedText)
            }

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(weekdays, id: \.self, content: dayButton)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 12))
    }

    private func dayButton(_ weekday: Int) -> some View {
        let isSelected = selection.contains(weekday)

        return Button {
            onToggle(weekday)
        } label: {
            VStack(spacing: 4) {
                Text(localCalendar.veryShortStandaloneWeekdaySymbols[weekday - 1])
                    .font(.footnote.bold())
                    .foregroundStyle(isSelected ? Color.onSignal : Color.ink)
                    .frame(width: circle, height: circle)
                    .background {
                        if isSelected {
                            Circle().fill(Color.signal)
                        } else {
                            Circle().strokeBorder(Color.outline, lineWidth: 1.5)
                        }
                    }
                // Shows the choice without relying on color.
                Image(systemName: "checkmark")
                    .font(.caption2.weight(.heavy))
                    .foregroundStyle(Color.accent)
                    .opacity(isSelected ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(localCalendar.standaloneWeekdaySymbols[weekday - 1])
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// One row of seven, or several rows at the largest text sizes.
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.adaptive(minimum: circle), spacing: 8)]
            : Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    }

    /// Starts on the first day of the week for the athlete's region.
    private var weekdays: [Int] {
        (0..<7).map { (calendar.firstWeekday - 1 + $0) % 7 + 1 }
    }

    /// Day names in the language the screen is shown in.
    private var localCalendar: Calendar {
        var calendar = calendar
        calendar.locale = locale
        return calendar
    }
}
