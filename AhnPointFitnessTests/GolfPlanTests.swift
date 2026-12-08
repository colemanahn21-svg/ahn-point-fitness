import XCTest
@testable import AhnPointFitness

final class GolfPlanTests: XCTestCase {

    /// The building caps the sim at an hour a day; the core plan has to fit it.
    func testEverySessionFitsTheHour() {
        for s in GolfPlan.sessions {
            XCTAssertLessThanOrEqual(s.minutes, 60, "\(s.name) runs \(s.minutes) min")
            XCTAssertGreaterThanOrEqual(s.minutes, 50, "\(s.name) wastes the slot")
            XCTAssertLessThanOrEqual(s.extra.minutes, 30, "\(s.name) extra goes past 90 min")
        }
    }

    /// One or two things per session, at most.
    func testNoSessionHasMoreThanTwoFocuses() {
        for s in GolfPlan.sessions {
            let parts = s.focus.components(separatedBy: CharacterSet(charactersIn: "+,"))
            XCTAssertLessThanOrEqual(parts.count, 2, s.name)
        }
    }

    func testScheduleWedIronsDriverFriOrSatCourseSun() {
        XCTAssertEqual(GolfPlan.session(for: .wed)?.id, "irons")
        XCTAssertEqual(GolfPlan.session(for: .fri)?.id, "driver")
        XCTAssertEqual(GolfPlan.session(for: .sat)?.id, "driver")
        XCTAssertEqual(GolfPlan.session(for: .sun)?.id, "course")
        for day in [ProgrammeDay.mon, .tue, .thu] {
            XCTAssertNil(GolfPlan.session(for: day), "\(day) is a weekday lift day")
        }
        let allDays = GolfPlan.sessions.flatMap(\.days)
        XCTAssertEqual(allDays.count, Set(allDays).count, "two sessions share a day")
    }

    /// Logged values are keyed by these ids; duplicates would collide.
    func testIDsAreUnique() {
        let sessionIDs = GolfPlan.sessions.map(\.id)
        XCTAssertEqual(sessionIDs.count, Set(sessionIDs).count)
        for s in GolfPlan.sessions {
            let metrics = s.metrics.map(\.id)
            XCTAssertEqual(metrics.count, Set(metrics).count, s.name)
            let trends = s.trends.map(\.id)
            XCTAssertEqual(trends.count, Set(trends).count, s.name)
            let drills = (s.blocks + [s.extra]).flatMap(\.drills).map(\.id)
            XCTAssertEqual(drills.count, Set(drills).count, s.name)
        }
    }

    func testIronsGreenPercent() {
        let log = GolfLog(date: .now, sessionID: "irons", values: ["greens": 6, "attempts": 10])
        let pct = GolfPlan.irons.trends.first { $0.id == "greenPct" }!
        XCTAssertEqual(pct.value(log), 60)
        let noAttempts = GolfLog(date: .now, sessionID: "irons", values: ["greens": 6])
        XCTAssertNil(pct.value(noAttempts))
    }

    func testCourseScoreScalesToNineHoles() {
        let per9 = GolfPlan.course.trends.first { $0.id == "toParPer9" }!
        let fourteen = GolfLog(date: .now, sessionID: "course", values: ["holes": 14, "toPar": 7])
        XCTAssertEqual(per9.value(fourteen)!, 4.5, accuracy: 0.001)
        let blankHoles = GolfLog(date: .now, sessionID: "course", values: ["toPar": 5])
        XCTAssertEqual(per9.value(blankHoles), 5, "blank holes means the planned nine")
    }

    func testDriverFairwayPercent() {
        let pct = GolfPlan.driver.trends.first { $0.id == "fairwayPct" }!
        let log = GolfLog(date: .now, sessionID: "driver", values: ["fairways": 9, "drives": 18])
        XCTAssertEqual(pct.value(log), 50)
    }

    /// Distance work is for driver and fairway woods only; irons are accuracy.
    func testIronSessionHasNoDistanceMetric() {
        let ids = GolfPlan.irons.metrics.map(\.id)
        XCTAssertFalse(ids.contains { $0.localizedCaseInsensitiveContains("carry") || $0.localizedCaseInsensitiveContains("speed") })
    }

    func testHomeSpeedIsShort() {
        XCTAssertLessThanOrEqual(GolfPlan.homeSpeed.minutes, 15)
        XCTAssertFalse(GolfPlan.homeSpeed.drills.isEmpty)
    }

    /// Rotational lifts carry a golf cue (shown when the row is expanded).
    func testRotationalLiftsCarryAGolfCue() {
        let cued = ["mon-c2", "tue-p1", "tue-e4", "thu-e2", "thu-e3", "thu-e4", "thu-e6",
                    "fri-d2", "fri-d3", "sat-b3"]
        let defs = ProgrammeDay.allCases.flatMap { Programme.exerciseDefs(for: $0) }
        for id in cued {
            let def = defs.first { $0.id == id }
            XCTAssertNotNil(def, id)
            XCTAssertTrue(def?.rationale?.contains("Golf:") == true, "\(id) lost its golf cue")
        }
    }

    /// Practice that can't happen at the sim stays out of the plan.
    func testNoPuttingOrChippingDrills() {
        for s in GolfPlan.sessions {
            for d in (s.blocks + [s.extra]).flatMap(\.drills) {
                XCTAssertFalse(d.name.localizedCaseInsensitiveContains("putt"), d.name)
                XCTAssertFalse(d.name.localizedCaseInsensitiveContains("chip"), d.name)
            }
        }
    }
}
