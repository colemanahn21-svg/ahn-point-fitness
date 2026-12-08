import XCTest
@testable import AhnPointFitness

/// Pins the exact exercise names, order and set counts the Log tab offers.
/// Logs are stored by exercise NAME: a changed name here orphans the history
/// already on the phone. Do not edit the expected lists to make a refactor
/// pass; if a name really has to change, that is a data migration.
final class LogTabGoldenTests: XCTestCase {
    private static let mon: [(String, Int)] = [
        ("Barbell Bench Press", 4),
        ("Barbell Bent-Over Row", 4),
        ("Incline DB Press", 3),
        ("Chest-Supported DB Row", 3),
        ("Cable Fly", 3),
        ("Half-Kneeling Cable Chop", 3),
        ("Face Pulls", 3),
    ]
    // Dec 2026, building gym: Back Squat is the only Lift A (no trap bar),
    // reverse lunges replace walking lunges (no room), calves on the leg press.
    private static let tue: [(String, Int)] = [
        ("Barbell Back Squat", 4),
        ("Romanian Deadlift", 4),
        ("DB Reverse Lunge", 3),
        ("Leg Curl", 3),
        ("Leg Press", 3),
        ("Leg Press Calf Press", 4),
    ]
    private static let thu: [(String, Int)] = [
        ("Seated DB OHP", 4),
        ("EZ-Bar Curl", 3),
        ("Cable Lateral Raise", 3),
        ("OH Tricep Extension", 3),
        ("Reverse Pec Deck", 3),
        ("Hammer Curl", 3),
        ("Dip Machine / CG Bench", 3),
        ("Incline DB Curl", 3),
    ]
    private static let fri: [(String, Int)] = [
        ("Med Ball Supine Throw", 2),
        ("Explosive Pull-Up", 2),
        ("SA DB Row (staggered)", 3),
        ("SA DB Push Press", 3),
        ("Landmine Row", 3),
        ("Landmine Press (half-kneel)", 3),
        ("Cable Face Pull", 2),
        ("Cable Pallof Press", 2),
        ("Cable Chop", 2),
    ]
    private static let sat: [(String, Int)] = [
        ("Box Jump", 3),
        ("Lateral Bound", 3),
        ("Battle Rope Rotational Slam", 3),
        ("Farmer's Carry", 2),
        ("Overhead Carry", 2),
        ("Bear Crawl", 2),
    ]

    private func assertSame(_ actual: [(String, Int)], _ expected: [(String, Int)],
                            _ label: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(actual.map(\.0), expected.map(\.0), "\(label): names/order", file: file, line: line)
        XCTAssertEqual(actual.map(\.1), expected.map(\.1), "\(label): set counts", file: file, line: line)
    }

    func testLogDaysInOrder() {
        XCTAssertEqual(LogTabProbe.days, [.mon, .tue, .thu, .fri, .sat])
    }

    func testMonday() { assertSame(LogTabProbe.offered(.mon), Self.mon, "mon") }
    func testTuesday() { assertSame(LogTabProbe.offered(.tue), Self.tue, "tue") }
    func testThursday() { assertSame(LogTabProbe.offered(.thu), Self.thu, "thu") }
    func testFriday() { assertSame(LogTabProbe.offered(.fri), Self.fri, "fri") }
    func testSaturday() { assertSame(LogTabProbe.offered(.sat), Self.sat, "sat") }
}
