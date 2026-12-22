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
            HStack(spacing: 0) {
                ForEach(week) { day in
                    DayMark(day: day, letter: letter(for: day.date))
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: practised \(practised.count) of 7 days")
        .accessibilityValue(practised.map { $0.date.formatted(.dateTime.weekday(.wide)) }.formatted(.list(type: .and)))
    }

    private var title: some View {
        Text("This week").font(.subheadline.bold()).foregroundStyle(.white)
    }

    private func count(_ days: Int) -> some View {
        Text("\(days) of 7 days").font(.footnote).foregroundStyle(Color.mutedText)
    }

    private func letter(for date: Date) -> String {
        stats.calendar.veryShortStandaloneWeekdaySymbols[stats.calendar.component(.weekday, from: date) - 1]
    }
}

private struct DayMark: View {
    let day: PracticeStats.Day
    let letter: String

    var body: some View {
        ZStack {
            if day.isToday {
                Circle().fill(Color.signal)
            } else if day.isPractised {
                Circle().fill(Color.signalDim)
            } else {
                Circle().strokeBorder(Color.outline, lineWidth: 1.5)
            }
            if day.isToday && day.isPractised {
                Image(systemName: "checkmark").font(.footnote.weight(.heavy))
            } else {
                Text(letter).font(.footnote.bold())
            }
        }
        .foregroundStyle(day.isToday || day.isPractised ? Color.night : Color.mutedText)
        .frame(width: 36, height: 36)
    }
}
