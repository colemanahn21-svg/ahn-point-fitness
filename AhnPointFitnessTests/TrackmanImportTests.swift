import XCTest
@testable import AhnPointFitness

/// Fixtures follow the shape of TrackMan's GraphQL responses (SI units).
final class TrackmanImportTests: XCTestCase {

    private struct NodeData: Decodable { let node: TrackmanActivityDetail? }

    private func detail(_ json: String) throws -> TrackmanActivityDetail {
        let data: NodeData = try TrackmanClient.decodeResponse(Data(json.utf8))
        return try XCTUnwrap(data.node)
    }

    private func stroke(_ club: String, target: Double? = nil, _ m: String) -> String {
        let t = target.map { "\($0)" } ?? "null"
        return #"{"club":"\#(club)","targetDistance":\#(t),"measurement":{\#(m)}}"#
    }

    private func session(_ strokes: [String], typename: String = "SimulatorSessionActivity") -> String {
        #"{"data":{"node":{"__typename":"\#(typename)","id":"A1","time":"2026-12-11T23:05:00.000Z","strokes":[\#(strokes.joined(separator: ","))]}}}"#
    }

    // MARK: Driver

    func testDriverSessionMapsSpeedCarryAndFairways() throws {
        let d = try detail(session([
            stroke("Driver", #""clubSpeed":46,"ballSpeed":68,"smashFactor":1.48,"carry":228,"totalSide":5"#),
            stroke("Driver", #""clubSpeed":47,"ballSpeed":70,"smashFactor":1.49,"carry":232,"totalSide":-20"#),
            stroke("Driver", #""clubSpeed":45,"ballSpeed":66,"smashFactor":1.47,"carry":230,"totalSide":15.9"#),
            stroke("3Wood", #""clubSpeed":44,"ballSpeed":64,"smashFactor":1.45,"carry":210,"totalSide":2"#),
            stroke("5Wood", #""carry":195,"totalSide":1"#),
        ]))
        XCTAssertEqual(TrackmanImport.guessSession(d), "driver")

        let v = TrackmanImport.values(d, for: "driver")
        XCTAssertEqual(v["ballSpeed"], 156.6)          // 70 m/s
        XCTAssertEqual(v["topSpeed"], 105.1)           // 47 m/s
        XCTAssertEqual(v["smash"], 1.48)
        XCTAssertEqual(v["avgCarry"], 252)             // 230 m
        XCTAssertEqual(v["woodCarry"], 230, "3-wood only, not the 5-wood")
        XCTAssertEqual(v["drives"], 3)
        XCTAssertEqual(v["fairways"], 2, "inside 17.5 yd (16.0 m) of the line")
    }

    // MARK: Irons

    func testIronProximityOnlyCountsShotsFrom125Plus() throws {
        let d = try detail(session([
            stroke("7Iron", target: 160, #""carry":155,"total":163,"totalSide":4"#),   // 5 m off
            stroke("8Iron", target: 140, #""carry":138,"total":141,"totalSide":0"#),   // 1 m off
            stroke("56Wedge", target: 80, #""carry":79,"total":80,"totalSide":0"#),    // under 125 yd
            stroke("7Iron", #""carry":160"#),                                          // no target
        ]))
        XCTAssertEqual(TrackmanImport.guessSession(d), "irons")
        let v = TrackmanImport.values(d, for: "irons")
        XCTAssertEqual(v["attempts"], 2)
        XCTAssertEqual(v["proximity"], 9.8)            // mean 3 m
        XCTAssertNil(v["greens"], "greens aren't in practice data; typed in")
        XCTAssertNil(v["ballSpeed"], "no distance or speed numbers on irons")
    }

    func testCombineScoreGoesToIrons() throws {
        let d = try detail(#"{"data":{"node":{"__typename":"CombineTestActivity","id":"C1","score":71.46,"strokes":[]}}}"#)
        XCTAssertEqual(TrackmanImport.guessSession(d), "irons")
        XCTAssertEqual(TrackmanImport.values(d, for: "irons")["combine"], 71.5)
    }

    // MARK: Course

    func testCoursePlayMapsTheScorecard() throws {
        let d = try detail(#"""
        {"data":{"node":{"__typename":"CoursePlayActivity","id":"R1","time":"2026-12-13T18:00:00Z",
          "course":{"displayName":"Sample Links"},
          "scorecard":{"toPar":-1,"numberOfHolesPlayed":11,
            "stat":{"fairwayHitFairway":5,"greenInRegulation":7,"doubleBogeys":1,"tripleBogeysOrWorse":1}}}}}
        """#)
        XCTAssertEqual(TrackmanImport.guessSession(d), "course")
        let v = TrackmanImport.values(d, for: "course")
        XCTAssertEqual(v["toPar"], -1)
        XCTAssertEqual(v["holes"], 11)
        XCTAssertEqual(v["fairways"], 5)
        XCTAssertEqual(v["greens"], 7)
        XCTAssertEqual(v["doubles"], 2)
        XCTAssertNil(v["penalties"])
        XCTAssertEqual(TrackmanImport.summary(d, label: "Course Play"), "TrackMan Course Play · Sample Links",
                       "the course name goes in the note so rounds on different courses can be told apart")
    }

    func testPracticeSummaryHasShotCountAndNoCourse() throws {
        let d = try detail(session([stroke("7Iron", #""carry":150"#), stroke("8Iron", #""carry":140"#)]))
        XCTAssertEqual(TrackmanImport.summary(d, label: "Simulator"), "TrackMan Simulator · 2 shots")
    }

    /// Every key the import writes must be a metric of that session, or the
    /// form would drop it on save.
    func testImportOnlyWritesKnownMetricIDs() throws {
        let d = try detail(session([
            stroke("Driver", target: 200, #""clubSpeed":46,"ballSpeed":68,"smashFactor":1.48,"carry":228,"total":240,"totalSide":5"#),
        ]))
        for s in GolfPlan.sessions {
            let ids = Set(s.metrics.map(\.id))
            XCTAssertTrue(Set(TrackmanImport.values(d, for: s.id).keys).isSubset(of: ids), s.id)
        }
    }

    // MARK: Wire format

    func testDatesWithAndWithoutFractionOrZone() {
        let expected = Date(timeIntervalSince1970: 1_796_595_600)   // 2026-12-06T22:20:00Z
        XCTAssertEqual(TrackmanClient.parseDate("2026-12-06T22:20:00Z"), expected)
        XCTAssertEqual(TrackmanClient.parseDate("2026-12-06T22:20:00.000Z"), expected)
        XCTAssertEqual(TrackmanClient.parseDate("2026-12-06T22:20:00"), expected)
        XCTAssertNil(TrackmanClient.parseDate("yesterday"))
    }

    func testUnauthorizedErrorBecomes401() {
        let body = Data(#"{"errors":[{"message":"The current user is not authorized to access this resource."}],"data":{"me":null}}"#.utf8)
        struct Me: Decodable { let me: String? }
        XCTAssertThrowsError(try { let _: Me = try TrackmanClient.decodeResponse(body) }()) { error in
            guard case TrackmanError.http(401, _) = error else { return XCTFail("\(error)") }
        }
    }

    func testActivityListDecodes() throws {
        struct Page: Decodable { let me: Me; struct Me: Decodable { let activities: Items }; struct Items: Decodable { let items: [TrackmanActivity] } }
        let body = Data(#"""
        {"data":{"me":{"activities":{"items":[
          {"__typename":"SimulatorSessionActivity","id":"A1","kind":"SIMULATOR","time":"2026-12-11T23:05:00Z","isHidden":false,"strokeCount":48},
          {"__typename":"CoursePlayActivity","id":"R1","kind":"COURSE_PLAY","time":"2026-12-13T18:00:00Z","isHidden":false}
        ]}}}}
        """#.utf8)
        let page: Page = try TrackmanClient.decodeResponse(body)
        XCTAssertEqual(page.me.activities.items.map(\.label), ["Simulator", "Course Play"])
        XCTAssertEqual(page.me.activities.items.first?.strokeCount, 48)
    }

    /// Approving in Safari suspends the app; those errors must not end sign-in.
    func testDroppedConnectionsAreRetriedOthersAreNot() {
        XCTAssertTrue(TrackmanAuth.isTransient(URLError(.networkConnectionLost)))
        XCTAssertTrue(TrackmanAuth.isTransient(URLError(.notConnectedToInternet)))
        XCTAssertTrue(TrackmanAuth.isTransient(URLError(.timedOut)))
        XCTAssertFalse(TrackmanAuth.isTransient(URLError(.cancelled)))
        XCTAssertFalse(TrackmanAuth.isTransient(URLError(.badServerResponse)))
        XCTAssertFalse(TrackmanAuth.isTransient(TrackmanError.loginExpired))
    }

    /// The page the password is typed on must be TrackMan's, over HTTPS.
    func testOnlyTrackmanHTTPSLoginPagesAreOpened() {
        XCTAssertTrue(TrackmanConfig.isTrustedLoginURL(URL(string: "https://login.trackmangolf.com/device?userCode=1")!))
        XCTAssertFalse(TrackmanConfig.isTrustedLoginURL(URL(string: "http://login.trackmangolf.com/device")!))
        XCTAssertFalse(TrackmanConfig.isTrustedLoginURL(URL(string: "https://trackmangolf.com.evil.example/device")!))
        XCTAssertFalse(TrackmanConfig.isTrustedLoginURL(URL(string: "https://eviltrackmangolf.com/device")!))
    }

    func testEveryEndpointIsHTTPS() {
        for e in [TrackmanConfig.deviceEndpoint, TrackmanConfig.tokenEndpoint,
                  TrackmanConfig.revocationEndpoint, TrackmanConfig.graphQLEndpoint] {
            XCTAssertEqual(URL(string: e)?.scheme, "https", e)
        }
        XCTAssertNil(TrackmanConfig.session.configuration.urlCache)
        XCTAssertNil(TrackmanConfig.session.configuration.httpCookieStorage)
    }

    // MARK: Store

    @MainActor
    func testOldLogFilesStillDecodeAndImportsAreRemembered() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("golf-logs.json")
        let old = #"{"version":1,"logs":[{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","date":"2026-12-07T19:00:00Z","sessionID":"irons","values":{"greens":6},"note":""}]}"#
        try Data(old.utf8).write(to: url)

        let store = GolfLogStore(url: url)
        XCTAssertEqual(store.logs.count, 1, "a file from before the import must still load")
        XCTAssertNil(store.logs[0].trackmanID)

        try store.add(GolfLog(date: .now, sessionID: "driver", values: [:], trackmanID: "A1"))
        XCTAssertTrue(GolfLogStore(url: url).hasImported("A1"))
        XCTAssertFalse(store.hasImported("A2"))
    }
}
