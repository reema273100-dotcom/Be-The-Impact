import SwiftUI

/// The week as a strip of 7 tall tiles. A practised day is filled and has a
/// tick; today has a thick dark frame and a "Today" tag. So no day relies on
/// colour alone.
struct WeekCard: View {
    let stats: PracticeStats
    /// On Home the card opens Progress, so it shows a "see your progress" row.
    var opensProgress = false

    var body: some View {
        let week = stats.week
        let practised = week.filter(\.isPractised)

        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(practised.count, format: .number)
                    .font(.system(size: 56, weight: .black, design: .rounded))
                    .foregroundStyle(Color.ink)
                Text("of 7 days\nthis week")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            WeekStrip(stats: stats)
            if opensProgress {
                HStack {
                    Text("See your progress")
                    Spacer()
                    Image(systemName: "chevron.forward")
                }
                .font(.title3.weight(.heavy))
                .foregroundStyle(Color.ink)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: practised \(practised.count) of 7 days")
        .accessibilityValue(practised.map { $0.date.formatted(.dateTime.weekday(.wide)) }.formatted(.list(type: .and)))
    }

}

/// The 7 day tiles on their own, for any card that shows the week.
struct WeekStrip: View {
    @Environment(\.locale) private var locale
    let stats: PracticeStats

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(stats.week) { day in
                DayTile(day: day, letter: letter(for: day.date))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func letter(for date: Date) -> String {
        var calendar = stats.calendar
        calendar.locale = locale
        return calendar.veryShortStandaloneWeekdaySymbols[calendar.component(.weekday, from: date) - 1]
    }
}

private struct DayTile: View {
    let day: PracticeStats.Day
    let letter: String

    var body: some View {
        VStack(spacing: 6) {
            Text("Today")
                .font(.subheadline.weight(.black))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .opacity(day.isToday ? 1 : 0)

            VStack(spacing: 10) {
                Text(letter)
                    .font(.title2.weight(.black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Image(systemName: day.isPractised ? "checkmark" : "minus")
                    .font(.headline.weight(.black))
            }
            .foregroundStyle(day.isPractised ? Color.onSignal : Color.ink)
            .frame(maxWidth: .infinity, minHeight: 92)
            .background(day.isPractised ? Color.signal : Color.chip, in: .rect(cornerRadius: 14))
            .overlay {
                if day.isToday {
                    RoundedRectangle(cornerRadius: 14).strokeBorder(Color.ink, lineWidth: 3)
                }
            }
        }
    }
}
