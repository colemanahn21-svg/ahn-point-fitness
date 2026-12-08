import SwiftUI

/// Logs one TrackMan session. Every number is optional.
struct GolfLogForm: View {
    @EnvironmentObject private var store: GolfLogStore
    @Environment(\.dismiss) private var dismiss
    @State var sessionID: String
    @State private var date = Date()
    @State private var text: [String: String] = [:]
    @State private var note = ""
    @State private var error: String?
    @FocusState private var focused: String?

    private var session: GolfSession { GolfPlan.session(id: sessionID) ?? GolfPlan.irons }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Session", selection: $sessionID) {
                        ForEach(GolfPlan.sessions) { Text($0.name).tag($0.id) }
                    }
                    .pickerStyle(.segmented)
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                        .environment(\.timeZone, ET.timeZone)
                        .environment(\.calendar, ET.calendar)
                }

                Section {
                    ForEach(session.metrics) { m in
                        HStack {
                            Text(m.label)
                            Spacer()
                            TextField("–", text: binding(m.id))
                                .keyboardType(m.allowsNegative ? .numbersAndPunctuation : .decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 100)
                                .focused($focused, equals: m.id)
                            if !m.unit.isEmpty {
                                Text(m.unit).foregroundStyle(Theme.text3)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { focused = m.id }
                    }
                } header: {
                    Text("Numbers")
                } footer: {
                    Text("All optional. Leave blank what you didn't track.")
                }

                Section("Note") {
                    TextField("One costly miss, what clicked", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                        .focused($focused, equals: "note")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Log Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.bold()
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focused = nil }
                }
            }
            .alert("Not saved", isPresented: Binding(get: { error != nil },
                                                     set: { if !$0 { error = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(error ?? "")
            }
        }
    }

    private func binding(_ id: String) -> Binding<String> {
        Binding(get: { text[id, default: ""] }, set: { text[id] = $0 })
    }

    private func save() {
        var values: [String: Double] = [:]
        for m in session.metrics {
            let raw = text[m.id, default: ""].trimmingCharacters(in: .whitespaces)
            guard !raw.isEmpty else { continue }
            guard let v = GolfLogStore.parse(raw), v.isFinite else {
                error = "\(m.label): \"\(raw)\" isn't a number."
                return
            }
            if v < 0 && !m.allowsNegative {
                error = "\(m.label) can't be negative."
                return
            }
            values[m.id] = v
        }
        let log = GolfLog(date: date, sessionID: sessionID, values: values,
                          note: note.trimmingCharacters(in: .whitespacesAndNewlines))
        do {
            try store.add(log)
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
