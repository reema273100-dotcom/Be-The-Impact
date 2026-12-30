//
//  PracticeDaysCard.swift
//  Be-The-Impact
//

import SwiftUI

/// Seven day buttons. A chosen day is filled, has a dark frame and a tick.
struct PracticeDaysCard: View {
    /// Weekday numbers, where 1 is Sunday.
    let selection: Set<Int>
    let onToggle: (Int) -> Void

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(weekdays, id: \.self, content: dayButton)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Practice days")
    }

    private func dayButton(_ weekday: Int) -> some View {
        let isSelected = selection.contains(weekday)

        return Button {
            onToggle(weekday)
        } label: {
            VStack(spacing: 2) {
                Text(typeSize.isAccessibilitySize
                     ? localCalendar.shortStandaloneWeekdaySymbols[weekday - 1]
                     : localCalendar.veryShortStandaloneWeekdaySymbols[weekday - 1])
                    .font(.headline.weight(.heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if isSelected {
                    Image(systemName: "checkmark").font(.caption.weight(.black))
                }
            }
            .foregroundStyle(isSelected ? Color.onSignal : Color.ink)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(isSelected ? Color.signal : .clear, in: .rect(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13)
                .strokeBorder(isSelected ? Color.ink : Color.outline, lineWidth: 2))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(localCalendar.standaloneWeekdaySymbols[weekday - 1])
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// One row of seven, or several rows at the largest text sizes.
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.adaptive(minimum: 84), spacing: 6)]
            : Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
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
