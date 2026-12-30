import SwiftUI

/// The week as a strip of 7 tall tiles. A practised day is filled and has a
/// tick; today has a thick dark frame and a "Today" tag. So no day relies on
/// colour alone. The whole card is a button that opens Progress.
struct WeekCard: View {
    let stats: PracticeStats
    let action: () -> Void

    var body: some View {
        let week = stats.week
        let practised = week.filter(\.isPractised)
        let locale = Locale.current
        let names = practised.map { $0.date.formatted(.dateTime.weekday(.wide).locale(locale)) }

        Button(action: action) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 10) {
                    Text(practised.count, format: .number)
                        .font(.system(size: 56, weight: .black, design: .rounded))
                    // The 7 is a number, not text, so it uses the same digits as the count.
                    Text("of \(week.count) days\nthis week")
                        .font(.title3.weight(.heavy))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.forward").font(.title3.weight(.bold))
                }
                .foregroundStyle(Color.ink)
                WeekStrip(stats: stats)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.card, in: .rect(cornerRadius: 24))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("This week: practiced \(practised.count) of \(week.count) days")
        .accessibilityValue(names.formatted(.list(type: .and).locale(locale)))
        .accessibilityHint("Opens Progress")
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
