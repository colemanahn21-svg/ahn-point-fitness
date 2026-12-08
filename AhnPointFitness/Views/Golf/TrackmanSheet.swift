import SwiftUI

/// Connect a TrackMan account, then pick a recent session to log. Picking
/// one opens the golf log form with TrackMan's numbers filled in.
struct TrackmanSheet: View {
    @EnvironmentObject private var auth: TrackmanAuth
    @EnvironmentObject private var store: GolfLogStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var code: TrackmanDeviceCode?
    @State private var copied = false
    @State private var waiting: Task<Void, Never>?
    @State private var activities: [TrackmanActivity]?
    @State private var loading = false
    @State private var opening: String?
    @State private var prefill: PrefillTarget?
    @State private var error: String?

    private struct PrefillTarget: Identifiable {
        let id: String
        let sessionID: String
        let prefill: GolfPrefill
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if auth.isConnected { sessions } else { connect }
                        if let error {
                            Text(error)
                                .font(Typography.bodySm)
                                .foregroundStyle(Theme.red)
                                .padding(.top, 12)
                        }
                    }
                    .padding(.horizontal, Theme.pagePaddingH)
                    .padding(.top, Theme.pagePaddingV)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .navigationTitle("TrackMan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
                if auth.isConnected {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Refresh") { Task { await load() } }
                            .disabled(loading)
                    }
                }
            }
        }
        .task { if auth.isConnected && activities == nil { await load() } }
        .onDisappear { waiting?.cancel() }
        .sheet(item: $prefill) { target in
            GolfLogForm(sessionID: target.sessionID, prefill: target.prefill)
                .environmentObject(store)
        }
    }

    // MARK: Connect

    @ViewBuilder
    private var connect: some View {
        InfoBlock(title: "How This Works",
                  text: "You sign in on TrackMan's own page; this app never sees your password. It then reads your sessions through the same unofficial API the TrackMan app uses: read-only, your account only, and it may stop working if TrackMan changes it. Typing numbers in by hand always still works.")

        if let code {
            GroupLabel(text: "Sign In", color: Theme.purple)
                .padding(.top, 8)
            Card {
                Text("Your code")
                    .font(Typography.bodySm)
                    .foregroundStyle(Theme.text3)
                HStack(alignment: .center) {
                    Text(code.userCode)
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundStyle(Theme.text)
                        .textSelection(.enabled)
                    Spacer(minLength: 8)
                    Button {
                        UIPasteboard.general.string = code.userCode
                        copied = true
                    } label: {
                        Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Theme.accentBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 8)
                Text("The TrackMan page should show the same code; if it asks for one, paste it. Approve it there, then come back here.")
                    .font(Typography.bodySm)
                    .foregroundStyle(Theme.text2)
                HStack(spacing: 8) {
                    ProgressView()
                    Text("Waiting for approval")
                        .font(Typography.bodySm)
                        .foregroundStyle(Theme.text3)
                }
                .padding(.top, 8)
            }
            primaryButton("Copy Code and Open TrackMan Login") {
                UIPasteboard.general.string = code.userCode
                copied = true
                openURL(code.loginURL)
            }
        } else {
            primaryButton(loading ? "Getting a Code" : "Connect TrackMan") {
                Task { await startSignIn() }
            }
            .disabled(loading)
        }
    }

    private func startSignIn() async {
        error = nil
        loading = true
        defer { loading = false }
        do {
            let c = try await auth.requestCode()
            copied = false
            code = c
            waiting?.cancel()
            waiting = Task {
                do {
                    try await auth.waitForApproval(c)
                    code = nil
                    await load()
                } catch is CancellationError {
                } catch {
                    code = nil
                    self.error = error.localizedDescription
                }
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    // MARK: Sessions

    @ViewBuilder
    private var sessions: some View {
        SectionLabel(text: "Last 60 Days")
        if let activities {
            if activities.isEmpty {
                Card {
                    Text("No TrackMan sessions yet. A session shows up here once the sim has synced it to your account.")
                        .font(Typography.body)
                        .foregroundStyle(Theme.text3)
                }
            } else {
                Card {
                    ForEach(Array(activities.enumerated()), id: \.element.id) { i, a in
                        if i > 0 { Rectangle().fill(Theme.border).frame(height: 1).padding(.vertical, 10) }
                        row(a)
                    }
                }
                Text("Pick a session to fill the log form. Sessions already logged are marked.")
                    .font(Typography.bodySm)
                    .foregroundStyle(Theme.text3)
                    .padding(.top, 4)
            }
        } else if loading {
            ProgressView().frame(maxWidth: .infinity).padding(.vertical, 24)
        }

        Button(role: .destructive) {
            auth.disconnect()
            activities = nil
        } label: {
            Text("Disconnect TrackMan")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
        .padding(.top, 16)
    }

    private func row(_ a: TrackmanActivity) -> some View {
        let logged = store.hasImported(a.id)
        return Button { Task { await open(a) } } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(a.label)
                        .font(Typography.exerciseName)
                        .foregroundStyle(Theme.text)
                    Text([GolfFormat.date(a.time), a.strokeCount.map { "\($0) shots" }]
                        .compactMap { $0 }.joined(separator: " · "))
                        .font(Typography.bodySm)
                        .foregroundStyle(Theme.text3)
                }
                Spacer(minLength: 8)
                if opening == a.id {
                    ProgressView()
                } else if logged {
                    Text("Logged")
                        .font(Typography.chip)
                        .foregroundStyle(Theme.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Theme.greenBg)
                        .clipShape(Capsule())
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.text3)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(opening != nil)
    }

    private func load() async {
        error = nil
        loading = true
        defer { loading = false }
        do {
            activities = try await TrackmanClient(auth: auth).recentActivities()
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func open(_ a: TrackmanActivity) async {
        error = nil
        opening = a.id
        defer { opening = nil }
        do {
            let detail = try await TrackmanClient(auth: auth).detail(id: a.id)
            let shots = detail.strokes.map { " · \($0.count) shots" } ?? ""
            prefill = PrefillTarget(
                id: a.id,
                sessionID: TrackmanImport.guessSession(detail),
                prefill: GolfPrefill(trackmanID: a.id, date: a.time,
                                     summary: "TrackMan \(a.label)\(shots)", detail: detail))
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Theme.accent)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.top, 12)
    }
}
