import SwiftUI
import Charts

/// The Golf tab: this week's TrackMan sessions, the log, and trends.
struct GolfView: View {
    @EnvironmentObject private var store: GolfLogStore
    @EnvironmentObject private var stretchSession: StretchSessionState
    @EnvironmentObject private var trackman: TrackmanAuth
    @State private var detail: GolfSession?
    @State private var showTrackman = false
    @State private var logging: LogTarget?
    @State private var deleteError: String?
    @State private var showHome = false

    struct LogTarget: Identifiable { let id: String }

    var body: some View {
        let today = StretchSchedule.today()
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(text: "This Week")
            Text(GolfPlan.weekNote)
                .font(Typography.bodySm)
                .foregroundStyle(Theme.text2)
                .lineSpacing(3)
                .padding(.bottom, 12)

            ForEach(GolfPlan.sessions) { s in
                GolfSessionCard(session: s,
                                isToday: s.days.contains(today),
                                logged: store.log(of: s.id, inWeekOf: .now)) {
                    detail = s
                }
            }

            GolfHomeCard(routine: GolfPlan.homeSpeed) { showHome = true }

            TrackmanCard(connected: trackman.isConnected) { showTrackman = true }

            Button {
                logging = LogTarget(id: GolfPlan.session(for: today)?.id ?? GolfPlan.irons.id)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                    Text("Log a Session")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)

            trends
            history
        }
        .sheet(item: $detail) { s in
            GolfSessionDetail(session: s)
                .environmentObject(store)
                .environmentObject(stretchSession)
        }
        .sheet(isPresented: $showTrackman) {
            TrackmanSheet()
                .environmentObject(trackman)
                .environmentObject(store)
        }
        .sheet(isPresented: $showHome) {
            GolfHomeSheet(routine: GolfPlan.homeSpeed)
        }
        .sheet(item: $logging) { target in
            GolfLogForm(sessionID: target.id)
                .environmentObject(store)
        }
        .alert("Not deleted", isPresented: Binding(get: { deleteError != nil },
                                                   set: { if !$0 { deleteError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
    }

    // MARK: Trends

    @ViewBuilder
    private var trends: some View {
        let withData = GolfPlan.sessions.filter { s in
            s.trends.contains { t in store.logs(for: s.id).contains { t.value($0) != nil } }
        }
        if !withData.isEmpty {
            SectionLabel(text: "Trends")
            ForEach(withData) { s in
                Card {
                    Text(s.name)
                        .font(Typography.cardTitle)
                        .foregroundStyle(Theme.text)
                        .padding(.bottom, 4)
                    ForEach(s.trends) { t in
                        GolfTrendRow(trend: t, logs: store.logs(for: s.id))
                    }
                }
            }
        }
    }

    // MARK: History

    @ViewBuilder
    private var history: some View {
        SectionLabel(text: "History")
        if store.logs.isEmpty {
            Card {
                Text("Nothing logged yet. Log after a session, even with no numbers; it still counts.")
                    .font(Typography.body)
                    .foregroundStyle(Theme.text3)
            }
        } else {
            Card {
                ForEach(Array(store.logs.prefix(20).enumerated()), id: \.element.id) { i, log in
                    if i > 0 { Rectangle().fill(Theme.border).frame(height: 1).padding(.vertical, 10) }
                    GolfHistoryRow(log: log)
                        .contextMenu {
                            Button(role: .destructive) {
                                do { try store.delete(log.id) } catch { deleteError = error.localizedDescription }
                            } label: { Label("Delete", systemImage: "trash") }
                        }
                }
                Text("Press and hold a session to delete it.")
                    .font(Typography.bodySm)
                    .foregroundStyle(Theme.text3)
                    .padding(.top, 12)
            }
        }
    }
}

// MARK: - Session card

struct GolfSessionCard: View {
    let session: GolfSession
    let isToday: Bool
    let logged: GolfLog?
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.green)
                    .frame(width: 28, height: 28)
                    .background(Theme.greenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.name)
                        .font(Typography.cardTitle)
                        .foregroundStyle(Theme.text)
                    Text("\(session.focus) · \(session.dayLabel) · \(session.minutes) min")
                        .font(Typography.cardSubtitle)
                        .foregroundStyle(Theme.text3)
                }
                Spacer(minLength: 8)
                status
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.text3)
            }
            .padding(Theme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius)
                .stroke(isToday ? Theme.accent : Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 10)
    }

    private var icon: String {
        switch session.id {
        case "driver": return "arrow.up.right"
        case "course": return "flag.fill"
        default: return "scope"
        }
    }

    @ViewBuilder
    private var status: some View {
        if let logged {
            pill("Done \(GolfFormat.weekday(logged.date))", color: Theme.green, bg: Theme.greenBg)
        } else if isToday {
            pill("Today", color: Theme.accent, bg: Theme.accentBg)
        }
    }

    private func pill(_ text: String, color: Color, bg: Color) -> some View {
        Text(text)
            .font(Typography.chip)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(bg)
            .clipShape(Capsule())
    }
}

// MARK: - Home routine

struct GolfHomeCard: View {
    let routine: GolfHomeRoutine
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: 12) {
                Image(systemName: "house.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.purple)
                    .frame(width: 28, height: 28)
                    .background(Theme.purpleBg)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 2) {
                    Text(routine.name)
                        .font(Typography.cardTitle)
                        .foregroundStyle(Theme.text)
                    Text("\(routine.schedule) · \(routine.minutes) min · no sim")
                        .font(Typography.cardSubtitle)
                        .foregroundStyle(Theme.text3)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.text3)
            }
            .padding(Theme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 10)
    }
}

struct GolfHomeSheet: View {
    let routine: GolfHomeRoutine
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(routine.schedule) · \(routine.minutes) min")
                            .font(Typography.cardSubtitle)
                            .foregroundStyle(Theme.text3)
                            .padding(.bottom, 12)
                        InfoBlock(title: "Why", text: routine.why)
                        GroupLabel(text: "The Ten Minutes", color: Theme.purple)
                            .padding(.top, 8)
                        ForEach(routine.drills) { ExerciseRow(exercise: $0) }
                    }
                    .padding(.horizontal, Theme.pagePaddingH)
                    .padding(.top, Theme.pagePaddingV)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .navigationTitle(routine.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - TrackMan

struct TrackmanCard: View {
    let connected: Bool
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: 12) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 28, height: 28)
                    .background(Theme.accentBg)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 2) {
                    Text(connected ? "Import from TrackMan" : "Connect TrackMan")
                        .font(Typography.cardTitle)
                        .foregroundStyle(Theme.text)
                    Text(connected ? "Pick a session, check the numbers, save" : "Fill the log from your TrackMan account")
                        .font(Typography.cardSubtitle)
                        .foregroundStyle(Theme.text3)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.text3)
            }
            .padding(Theme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 10)
    }
}

// MARK: - Trend row

struct GolfTrendRow: View {
    let trend: GolfTrend
    let logs: [GolfLog]

    private struct Point: Identifiable {
        let id: UUID
        let date: Date
        let value: Double
    }

    var body: some View {
        let points = logs.compactMap { log in trend.value(log).map { Point(id: log.id, date: log.date, value: $0) } }
            .sorted { $0.date < $1.date }
        if let latest = points.last {
            let best = trend.lowerIsBetter ? points.map(\.value).min()! : points.map(\.value).max()!
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(trend.label)
                        .font(Typography.exerciseNameSm)
                        .foregroundStyle(Theme.text2)
                    Spacer()
                    Text("Last \(format(latest.value)) · Best \(format(best))")
                        .font(Typography.dataMonoSm)
                        .foregroundStyle(Theme.text)
                }
                if points.count >= 2 {
                    Chart(points) { p in
                        LineMark(x: .value("Date", p.date), y: .value(trend.label, p.value))
                            .foregroundStyle(Theme.accent)
                        PointMark(x: .value("Date", p.date), y: .value(trend.label, p.value))
                            .foregroundStyle(Theme.accent)
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 100)
                    .environment(\.timeZone, ET.timeZone)
                }
            }
            .padding(.top, 10)
        }
    }

    private func format(_ v: Double) -> String {
        let unit = trend.unit.isEmpty || trend.unit == "%" ? trend.unit : " \(trend.unit)"
        return GolfFormat.number(v, decimals: trend.decimals) + unit
    }
}

// MARK: - History row

struct GolfHistoryRow: View {
    let log: GolfLog

    var body: some View {
        let session = GolfPlan.session(id: log.sessionID)
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session?.name ?? log.sessionID)
                    .font(Typography.exerciseName)
                    .foregroundStyle(Theme.text)
                Spacer()
                Text(GolfFormat.date(log.date))
                    .font(Typography.bodySm)
                    .foregroundStyle(Theme.text3)
            }
            let summary = GolfFormat.summary(log, session: session)
            if !summary.isEmpty {
                Text(summary)
                    .font(Typography.dataMonoSm)
                    .foregroundStyle(Theme.text2)
            }
            if !log.note.isEmpty {
                Text(log.note)
                    .font(Typography.bodySm)
                    .italic()
                    .foregroundStyle(Theme.text3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

// MARK: - Formatting

enum GolfFormat {
    static func number(_ v: Double, decimals: Int) -> String {
        String(format: "%.\(decimals)f", v)
    }

    static func summary(_ log: GolfLog, session: GolfSession?) -> String {
        guard let session else { return "" }
        return session.metrics.compactMap { m in
            guard let v = log.values[m.id] else { return nil }
            let unit = m.unit.isEmpty ? "" : " \(m.unit)"
            return "\(m.label) \(number(v, decimals: m.decimals))\(unit)"
        }
        .joined(separator: " · ")
    }

    private static let weekdayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.timeZone = ET.timeZone
        f.dateFormat = "EEE"
        return f
    }()

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.timeZone = ET.timeZone
        f.dateFormat = "EEE M/d"
        return f
    }()

    static func weekday(_ d: Date) -> String { weekdayFormatter.string(from: d) }
    static func date(_ d: Date) -> String { dateFormatter.string(from: d) }
}
