import Foundation

/// One logged TrackMan session. Every number is optional: a log with no
/// values still records that the session happened.
struct GolfLog: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var sessionID: String
    /// Keyed by `GolfMetric.id`.
    var values: [String: Double]
    var note: String = ""
    /// The TrackMan activity this was imported from. Optional, so files
    /// written before the import existed still decode (still version 1).
    var trackmanID: String? = nil
}

/// Golf logs live in their own JSON file, apart from the SwiftData store,
/// so nothing here can touch workout history or its export format.
@MainActor
final class GolfLogStore: ObservableObject {
    /// Newest first.
    @Published private(set) var logs: [GolfLog] = []

    private let url: URL

    private struct File: Codable {
        var version = 1
        var logs: [GolfLog]
    }

    init(url: URL = GolfLogStore.defaultURL) {
        self.url = url
        load()
    }

    nonisolated static var defaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("golf-logs.json")
    }

    // MARK: Reading

    func logs(for sessionID: String) -> [GolfLog] {
        logs.filter { $0.sessionID == sessionID }
    }

    /// Whether a TrackMan activity has already been logged.
    func hasImported(_ trackmanID: String) -> Bool {
        logs.contains { $0.trackmanID == trackmanID }
    }

    /// The latest log of this session in the ET calendar week containing `date`.
    func log(of sessionID: String, inWeekOf date: Date) -> GolfLog? {
        guard let week = ET.weekStart(date) else { return nil }
        return logs.first { $0.sessionID == sessionID && ET.weekStart($0.date) == week }
    }

    // MARK: Writing

    func add(_ log: GolfLog) throws {
        let before = logs
        logs.append(log)
        logs.sort { $0.date > $1.date }
        do { try save() } catch { logs = before; throw error }
    }

    func delete(_ id: UUID) throws {
        let before = logs
        logs.removeAll { $0.id == id }
        do { try save() } catch { logs = before; throw error }
    }

    /// Reads "12", "12.5", "12,5" and "-3"; nil for blank or unreadable text.
    static func parse(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: "−", with: "-")
        guard !t.isEmpty else { return nil }
        return Double(t)
    }

    // MARK: File

    private func load() {
        guard let data = try? Data(contentsOf: url) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let file = try? decoder.decode(File.self, from: data) {
            logs = file.logs.sorted { $0.date > $1.date }
        } else {
            // Keep an unreadable file instead of overwriting it on the next save.
            let aside = url.deletingPathExtension()
                .appendingPathExtension("unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: aside)
            print("GolfLogStore: unreadable log file moved to \(aside.lastPathComponent)")
        }
    }

    private func save() throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(File(logs: logs))
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
}
