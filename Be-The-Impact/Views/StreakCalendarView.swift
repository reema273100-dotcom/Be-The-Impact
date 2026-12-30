import SwiftData
import SwiftUI

/// A month of practice with big day cells. A practised day is filled and
/// has a tick, today has a thick frame, so nothing relies on colour alone.
struct StreakCalendarView: View {
    @Query private var sessions: [PracticeSession]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.locale) private var locale
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        let stats = PracticeStats(sessions: sessions)
        let practised = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        let days = daysInMonth()
        let count = days.compactMap { $0 }.filter { practised.contains($0) }.count

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenTitle("Streak")
                let layout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: 12))
                    : AnyLayout(HStackLayout(spacing: 12))
                layout {
                    bigStat(stats.streak, label: CountText.daysInARow(stats.streak), systemImage: "flame.fill")
                    bigStat(count, label: CountText.daysPracticed(count, in: month), systemImage: "checkmark")
                }
                .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 14) {
                    monthHeader
                    LazyVGrid(columns: columns, spacing: 6) {
                        ForEach(weekdayLetters.indices, id: \.self) { i in
                            Text(weekdayLetters[i])
                                .font(.headline.weight(.black))
                                .foregroundStyle(Color.ink)
                                .accessibilityHidden(true)
                        }
                        ForEach(days.indices, id: \.self) { i in
                            if let day = days[i] {
                                DayCell(date: day, isPractised: practised.contains(day),
                                        isToday: calendar.isDateInToday(day), calendar: calendar)
                            } else {
                                Color.clear.frame(height: 64).accessibilityHidden(true)
                            }
                        }
                    }
                }
                .padding(14)
                .background(Color.card, in: .rect(cornerRadius: 24))
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.screen)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var monthHeader: some View {
        HStack {
            monthButton("Previous month", systemImage: "chevron.backward", by: -1)
            Text(month, format: .dateTime.month(.wide).year())
                .font(.title2.weight(.black))
                .foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            monthButton("Next month", systemImage: "chevron.forward", by: 1)
        }
    }

    private func monthButton(_ label: LocalizedStringKey, systemImage: String, by step: Int) -> some View {
        Button {
            month = calendar.date(byAdding: .month, value: step, to: month) ?? month
        } label: {
            Image(systemName: systemImage)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.ink)
                .frame(width: 56, height: 56)
                .background(Color.chip, in: .circle)
        }
        .accessibilityLabel(label)
    }

    private func bigStat(_ value: Int, label: String, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: systemImage)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.onSignal)
                .frame(width: 48, height: 48)
                .background(Color.signal, in: .rect(cornerRadius: 14))
                .accessibilityHidden(true)
                .padding(.bottom, 6)
            Text(value, format: .number)
                .font(.system(size: 44, weight: .black, design: .rounded))
                .foregroundStyle(Color.ink)
            Text(label).font(.headline).foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }

    /// The month's days, with nil padding so day 1 sits under its weekday.
    private func daysInMonth() -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let first = calendar.component(.weekday, from: month)
        let leading = (first - calendar.firstWeekday + 7) % 7
        let dates = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: leading) + dates.map { calendar.startOfDay(for: $0) }
    }

    private var weekdayLetters: [String] {
        var calendar = calendar
        calendar.locale = locale
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...] + symbols[..<start])
    }
}

private struct DayCell: View {
    let date: Date
    let isPractised: Bool
    let isToday: Bool
    let calendar: Calendar

    var body: some View {
        VStack(spacing: 2) {
            Text(calendar.component(.day, from: date), format: .number)
                .font(.title3.weight(.black))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Image(systemName: isPractised ? "checkmark" : "minus")
                .font(.footnote.weight(.black))
                .opacity(isPractised ? 1 : 0.5)
        }
        .foregroundStyle(isPractised ? Color.onSignal : Color.ink)
        .frame(maxWidth: .infinity, minHeight: 64)
        .background(isPractised ? Color.signal : Color.chip, in: .rect(cornerRadius: 12))
        .overlay {
            if isToday {
                RoundedRectangle(cornerRadius: 12).strokeBorder(Color.ink, lineWidth: 3)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(date, format: .dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue(isToday ? (isPractised ? "Today, practiced" : "Today, not practiced") : (isPractised ? "Practiced" : "Not practiced"))
    }
}

#if DEBUG
#Preview {
    NavigationStack { StreakCalendarView() }.modelContainer(DemoData.container)
}
#endif
