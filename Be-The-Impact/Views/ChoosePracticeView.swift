import SwiftUI

struct ChoosePracticeView: View {
    let onStart: (PracticeRequest) -> Void

    @AppStorage(SettingKey.kata) private var kataID = Kata.all[0].id

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ScreenTitle("Choose practice").padding(.bottom, 24)
                SectionLabel("Kata")
                ForEach(Kata.all) { kata in
                    KataRow(kata: kata, isSelected: kata.id == kataID) { kataID = kata.id }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.night)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button("Warm up first") { start(warmUp: true) }
                    .buttonStyle(FilledButtonStyle())
                Button("Skip warm-up") { start(warmUp: false) }
                    .buttonStyle(FilledButtonStyle(fill: .chip, text: .white))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.night)
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func start(warmUp: Bool) {
        onStart(PracticeRequest(kata: .with(id: kataID), warmUp: warmUp))
    }
}

private struct KataRow: View {
    let kata: Kata
    let isSelected: Bool
    let select: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: select) {
            HStack(spacing: 14) {
                RadioMark(isSelected: isSelected)
                let layout = typeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                    : AnyLayout(HStackLayout())
                layout {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(kata.name).font(.headline.bold()).foregroundStyle(.white)
                        Text("\(kata.moves) moves · about \(kata.minutes) min")
                            .font(.subheadline)
                            .foregroundStyle(Color.mutedText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Beginner")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.chip, in: .rect(cornerRadius: 6))
                }
            }
            .padding(16)
            .frame(minHeight: 72)
            .background(Color.card, in: .rect(cornerRadius: 12))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12).strokeBorder(Color.signal, lineWidth: 2)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    NavigationStack { ChoosePracticeView { _ in } }.preferredColorScheme(.dark)
}
