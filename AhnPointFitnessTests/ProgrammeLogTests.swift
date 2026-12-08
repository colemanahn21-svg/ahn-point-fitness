import XCTest
@testable import AhnPointFitness

/// The programme is the one source of the Log tab's exercises.
final class ProgrammeLogTests: XCTestCase {
    private var allDefs: [(ProgrammeDay, ExerciseDef)] {
        ProgrammeDay.allCases.flatMap { day in Programme.exerciseDefs(for: day).map { (day, $0) } }
    }

    /// A lettered exercise ("A1. ", "B. ", "P2. ") must say whether it is
    /// logged, so a new lift can't silently miss the Log tab.
    func testEveryLetteredExerciseSaysHowItIsLogged() {
        let lettered = allDefs.filter { $0.1.name.range(of: #"^[A-Z][0-9]*\. "#, options: .regularExpression) != nil }
        XCTAssertGreaterThan(lettered.count, 40)
        for (day, def) in lettered {
            XCTAssertNotNil(def.logAs, "\(day) \(def.id) \(def.name): add logAs: .name(...) or .notLogged")
        }
    }

    func testEveryLoggedExerciseHasASetCount() {
        for (day, def) in allDefs {
            guard case .name(let name, let override)? = def.logAs else { continue }
            XCTAssertFalse(name.trimmingCharacters(in: .whitespaces).isEmpty, "\(day) \(def.id)")
            XCTAssertTrue(override != nil || Programme.setCount(fromChips: def.chips) != nil,
                          "\(day) \(def.id): no leading N× chip and no sets: override")
        }
    }

    func testLogNamesAreUniqueWithinADay() {
        for day in LogContent.orderedDays {
            let names = Programme.loggable(for: day).map(\.name)
            XCTAssertEqual(names.count, Set(names).count, "\(day)")
        }
    }

    func testDaysWithoutLogsOfferNothing() {
        XCTAssertTrue(Programme.loggable(for: .wed).isEmpty)
        XCTAssertTrue(Programme.loggable(for: .sun).isEmpty)
    }

    func testSetCountFromChips() {
        XCTAssertEqual(Programme.setCount(fromChips: ["4×6-8", "3-1-1-0"]), 4)
        XCTAssertEqual(Programme.setCount(fromChips: ["2×40 yd"]), 2)
        XCTAssertEqual(Programme.setCount(fromChips: ["12×5"]), 12)
        XCTAssertNil(Programme.setCount(fromChips: ["15", "2-0-1-0"]))
        XCTAssertNil(Programme.setCount(fromChips: ["10/side"]))
        XCTAssertNil(Programme.setCount(fromChips: []))
    }

    func testExplicitSetOverrideWins() {
        let def = ExerciseDef("x", "A. X", ["4×5"], nil, logAs: .name("X", sets: 2))
        XCTAssertEqual(Programme.loggable(def), LoggableExercise("X", 2))
        XCTAssertNil(Programme.loggable(ExerciseDef("y", "B. Y", ["3×5"], nil, logAs: .notLogged)))
    }

    /// Every lift day opens with an explosive power primer before the main
    /// lifts; the hard conditioning comes at the end.
    func testEveryLiftDayStartsWithAPowerPrimer() {
        for day in LogContent.orderedDays {
            let firstGroup = Programme.content(for: day).sections.lazy.compactMap { section -> GroupBlock? in
                if case .groups(let blocks) = section { return blocks.first }
                return nil
            }.first
            XCTAssertEqual(firstGroup?.labelColor, .orange, "\(day): first block should be the power primer")
        }
    }

    /// The building gym has no trap bar or kettlebells, and its med balls
    /// bounce, so nothing may call for them.
    func testProgrammeOnlyUsesTheBuildingGymsEquipment() {
        var text: [String] = []
        for day in ProgrammeDay.allCases {
            for section in Programme.content(for: day).sections {
                switch section {
                case .groups(let blocks):
                    for b in blocks { text.append(b.label ?? ""); for e in b.exercises { text += [e.name, e.rationale ?? ""] } }
                case .abCircuit(let title, let label, let items):
                    text += [title, label]; for e in items { text += [e.name, e.rationale ?? ""] }
                case .hiftFinisher(let title, let heading, let body, let footer),
                     .conditioningCircuit(let title, let heading, let body, let footer):
                    text += [title, heading, body, footer]
                default: break
                }
            }
        }
        XCTAssertGreaterThan(text.count, 100)
        for line in text {
            for banned in ["Kettlebell", "Trap Bar", "Med Ball Rotational Slam", "Med Ball Overhead Slam"] {
                XCTAssertFalse(line.localizedCaseInsensitiveContains(banned), "the gym has no \(banned): \(line)")
            }
            XCTAssertNil(line.range(of: #"\bKB\b"#, options: .regularExpression), "the gym has no kettlebells: \(line)")
        }
    }
}
