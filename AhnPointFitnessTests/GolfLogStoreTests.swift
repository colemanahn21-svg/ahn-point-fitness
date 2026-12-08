import XCTest
@testable import AhnPointFitness

@MainActor
final class GolfLogStoreTests: XCTestCase {
    private var dir: URL!
    private var url: URL { dir.appendingPathComponent("golf-logs.json") }

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: dir)
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 19) -> Date {
        ET.calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    func testLogsSurviveReload() throws {
        let store = GolfLogStore(url: url)
        let log = GolfLog(date: date(2026, 12, 9), sessionID: "irons",
                          values: ["greens": 7, "attempts": 12], note: "Fade held")
        try store.add(log)

        let reloaded = GolfLogStore(url: url)
        XCTAssertEqual(reloaded.logs, [log])
    }

    func testNewestFirstAndDelete() throws {
        let store = GolfLogStore(url: url)
        let older = GolfLog(date: date(2026, 12, 6), sessionID: "driver", values: ["topSpeed": 104])
        let newer = GolfLog(date: date(2026, 12, 9), sessionID: "irons", values: [:])
        try store.add(older)
        try store.add(newer)
        XCTAssertEqual(store.logs.map(\.id), [newer.id, older.id])

        try store.delete(newer.id)
        XCTAssertEqual(GolfLogStore(url: url).logs, [older])
    }

    /// "This week" is the ET calendar week, Monday onward.
    func testDoneThisWeekUsesTheCalendarWeek() throws {
        let store = GolfLogStore(url: url)
        // Sun Dec 6 is the previous ET week; Fri Dec 11 is this one.
        try store.add(GolfLog(date: date(2026, 12, 6), sessionID: "course", values: [:]))
        let wed = date(2026, 12, 9)
        XCTAssertNil(store.log(of: "course", inWeekOf: wed))

        let fri = GolfLog(date: date(2026, 12, 11), sessionID: "course", values: ["toPar": 3])
        try store.add(fri)
        XCTAssertEqual(store.log(of: "course", inWeekOf: date(2026, 12, 12))?.id, fri.id)
        XCTAssertNil(store.log(of: "irons", inWeekOf: wed))
    }

    func testUnreadableFileIsSetAsideNotOverwritten() throws {
        try Data("not json".utf8).write(to: url)
        let store = GolfLogStore(url: url)
        XCTAssertTrue(store.logs.isEmpty)
        let names = try FileManager.default.contentsOfDirectory(atPath: dir.path)
        XCTAssertTrue(names.contains { $0.contains("unreadable") }, "\(names)")
    }

    func testParse() {
        XCTAssertEqual(GolfLogStore.parse("104.5"), 104.5)
        XCTAssertEqual(GolfLogStore.parse(" 22,5 "), 22.5)
        XCTAssertEqual(GolfLogStore.parse("-3"), -3)
        XCTAssertEqual(GolfLogStore.parse("−2"), -2)
        XCTAssertNil(GolfLogStore.parse(""))
        XCTAssertNil(GolfLogStore.parse("abc"))
    }
}
