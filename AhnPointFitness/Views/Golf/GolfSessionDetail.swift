import SwiftUI

/// The full plan for one TrackMan session, opened from the Golf tab.
struct GolfSessionDetail: View {
    let session: GolfSession
    @EnvironmentObject private var store: GolfLogStore
    @EnvironmentObject private var stretchSession: StretchSessionState
    @Environment(\.dismiss) private var dismiss
    @State private var logging = false
    @State private var warmup: StretchRoutine?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(session.focus) · \(session.dayLabel) · \(session.minutes) min")
                            .font(Typography.cardSubtitle)
                            .foregroundStyle(Theme.text3)
                            .padding(.bottom, 12)

                        InfoBlock(title: "Why", text: session.why)

                        beforeTheHour

                        ForEach(session.blocks) { block in
                            blockView(block, label: "\(block.title) · \(block.minutes) min", color: Theme.text2)
                        }

                        blockView(session.extra,
                                  label: "\(session.extra.title) · +\(session.extra.minutes) min",
                                  color: Theme.yellow)

                        if let last = store.logs(for: session.id).first {
                            SectionLabel(text: "Last Time")
                            Card { GolfHistoryRow(log: last) }
                        }

                        Button { logging = true } label: {
                            Text("Log This Session")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Theme.accent)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, Theme.pagePaddingH)
                    .padding(.top, Theme.pagePaddingV)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .navigationTitle(session.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $logging) {
            GolfLogForm(sessionID: session.id)
                .environmentObject(store)
        }
        .fullScreenCover(item: $warmup) { r in
            StretchPlayerView(routine: r).environmentObject(stretchSession)
        }
    }

    private var beforeTheHour: some View {
        let routine = StretchLibrary.Golf.preRound
        return VStack(alignment: .leading, spacing: 0) {
            GroupLabel(text: "Before the Hour", color: Theme.purple)
            Text(GolfPlan.beforeTheHour)
                .font(Typography.bodySm)
                .foregroundStyle(Theme.text2)
                .lineSpacing(3)
                .padding(.bottom, 8)
            Button { warmup = routine } label: {
                HStack(spacing: 12) {
                    Image(systemName: "figure.golf")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.purple)
                        .frame(width: 28, height: 28)
                        .background(Theme.purpleBg)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(routine.name)
                            .font(Typography.exerciseName)
                            .foregroundStyle(Theme.text)
                        Text(routine.durationLabel)
                            .font(Typography.bodySm)
                            .foregroundStyle(Theme.text3)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Theme.purple)
                }
                .padding(.horizontal, Theme.rowPaddingH)
                .padding(.vertical, Theme.rowPaddingV)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surface2)
                .clipShape(RoundedRectangle(cornerRadius: Theme.rowRadius))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private func blockView(_ block: GolfBlock, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GroupLabel(text: label, color: color)
            ForEach(block.drills) { ExerciseRow(exercise: $0) }
        }
        .padding(.bottom, 10)
    }
}
