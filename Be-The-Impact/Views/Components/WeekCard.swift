import SwiftUI

struct WeekCard: View {
    let stats: PracticeStats

    var body: some View {
        let week = stats.week
        let practised = week.filter(\.isPractised)

        VStack(alignment: .leading, spacing: 16) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    title
                    Spacer()
                    count(practised.count)
                }
                VStack(alignment: .leading, spacing: 4) {
                    title
                    count(practised.count)
                }
            }
            HStack(spacing: 4) {
                ForEach(week) { day in
                    DayMark(day: day, letter: letter(for: day.date))
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: practised \(practised.count) of 7 days")
        .accessibilityValue(practised.map { $0.date.formatted(.dateTime.weekday(.wide)) }.formatted(.list(type: .and)))
    }

    private var title: some View {
        Text("This week").font(.headline).foregroundStyle(Color.ink)
    }

    private func count(_ days: Int) -> some View {
        Text("\(days) of 7 days").font(.subheadline).foregroundStyle(Color.mutedText)
    }

    private func letter(for date: Date) -> String {
        stats.calendar.veryShortStandaloneWeekdaySymbols[stats.calendar.component(.weekday, from: date) - 1]
    }
}

/// A practised day shows a tick, so it doesn't rely on colour alone.
/// Today has a thick ring; the letter sits under the circle.
private struct DayMark: View {
    let day: PracticeStats.Day
    let letter: String

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                if day.isPractised {
                    Circle().fill(day.isToday ? Color.signal : Color.signalSoft)
                    Image(systemName: "checkmark")
                        .font(.title3.weight(.heavy))
                        .foregroundStyle(day.isToday ? Color.onSignal : Color.onSignalSoft)
                } else {
                    Circle().strokeBorder(Color.outline, lineWidth: 2)
                }
                if day.isToday {
                    Circle().strokeBorder(Color.signal, lineWidth: 4)
                }
            }
            .frame(maxWidth: 46)
            .aspectRatio(1, contentMode: .fit)

            Text(letter)
                .font(.callout.weight(day.isToday ? .heavy : .semibold))
                .foregroundStyle(day.isToday ? Color.ink : Color.mutedText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
