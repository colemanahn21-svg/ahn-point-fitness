import Foundation

// MARK: - Models (only the fields the golf log uses; all SI units)

struct TrackmanActivity: Decodable, Identifiable, Equatable {
    let id: String
    let typename: String
    let kind: String?
    let time: Date
    let isHidden: Bool?
    let strokeCount: Int?

    enum CodingKeys: String, CodingKey {
        case id, kind, time, isHidden, strokeCount
        case typename = "__typename"
    }

    /// The kinds the import understands, with a readable name.
    static let labels: [String: String] = [
        "SessionActivity": "Practice",
        "SimulatorSessionActivity": "Simulator",
        "VirtualRangeSessionActivity": "Virtual Range",
        "ShotAnalysisSessionActivity": "Shot Analysis",
        "TestActivity": "Test",
        "CombineTestActivity": "Combine",
        "CoursePlayActivity": "Course Play",
    ]

    var label: String { Self.labels[typename] ?? typename }
}

struct TrackmanActivityDetail: Decodable, Equatable {
    let typename: String
    let id: String?
    let time: Date?
    let strokes: [Stroke]?
    let score: Double?
    let scorecard: Scorecard?
    let course: Course?

    enum CodingKeys: String, CodingKey {
        case id, time, strokes, score, scorecard, course
        case typename = "__typename"
    }

    struct Stroke: Decodable, Equatable {
        /// Codes such as "Driver", "3Wood", "7Iron", "PitchingWedge", "56Wedge".
        let club: String?
        /// Metres to the target the shot was aimed at, when one was set.
        let targetDistance: Double?
        let measurement: Measurement?
    }

    struct Measurement: Decodable, Equatable {
        let clubSpeed: Double?      // m/s
        let ballSpeed: Double?      // m/s
        let smashFactor: Double?
        let carry: Double?          // m
        let total: Double?          // m
        let side: Double?           // m, right positive
        let carrySide: Double?
        let totalSide: Double?
    }

    struct Course: Decodable, Equatable {
        let displayName: String?
    }

    struct Scorecard: Decodable, Equatable {
        let toPar: Int?
        let numberOfHolesPlayed: Int?
        let stat: Stat?
    }

    struct Stat: Decodable, Equatable {
        let fairwayHitFairway: Int?
        let greenInRegulation: Int?
        let doubleBogeys: Int?
        let tripleBogeysOrWorse: Int?
    }
}

// MARK: - Client

private struct GraphQLEnvelope<T: Decodable>: Decodable {
    let data: T?
    let errors: [Err]?
    struct Err: Decodable { let message: String }
}

/// Read-only GraphQL calls against TrackMan's cloud (see `TrackmanAuth`).
@MainActor
struct TrackmanClient {
    let auth: TrackmanAuth
    var session: URLSession = TrackmanConfig.session

    static let activitiesQuery = """
    query Activities($timeFrom: DateTime, $take: Int) {
      me {
        activities(timeFrom: $timeFrom, take: $take) {
          items {
            __typename id kind time isHidden
            ... on SessionActivity { strokeCount }
            ... on SimulatorSessionActivity { strokeCount }
            ... on VirtualRangeSessionActivity { strokeCount }
            ... on ShotAnalysisSessionActivity { strokeCount }
          }
        }
      }
    }
    """

    static let detailQuery = """
    query Activity($id: ID!) {
      node(id: $id) {
        __typename
        ... on PlayerActivity { id time }
        ... on SessionActivityInterface {
          strokes { club targetDistance measurement { clubSpeed ballSpeed smashFactor carry total side carrySide totalSide } }
        }
        ... on CombineTestActivity { score }
        ... on CoursePlayActivity {
          course { displayName }
          scorecard { toPar numberOfHolesPlayed stat { fairwayHitFairway greenInRegulation doubleBogeys tripleBogeysOrWorse } }
        }
      }
    }
    """

    /// Recent activities the import understands, newest first.
    func recentActivities(days: Int = 60) async throws -> [TrackmanActivity] {
        struct Data_: Decodable { let me: Me? }
        struct Me: Decodable { let activities: Page }
        struct Page: Decodable { let items: [TrackmanActivity] }
        let from = Date().addingTimeInterval(-Double(days) * 86_400)
        let data: Data_ = try await run(Self.activitiesQuery, [
            "timeFrom": ISO8601DateFormatter().string(from: from),
            "take": 50,
        ])
        return (data.me?.activities.items ?? [])
            .filter { $0.isHidden != true && TrackmanActivity.labels[$0.typename] != nil }
            .sorted { $0.time > $1.time }
    }

    func detail(id: String) async throws -> TrackmanActivityDetail {
        struct Data_: Decodable { let node: TrackmanActivityDetail? }
        let data: Data_ = try await run(Self.detailQuery, ["id": id])
        guard let node = data.node else { throw TrackmanError.api("activity not found") }
        return node
    }

    /// One retry for a dropped connection (the app was in the background).
    private func run<T: Decodable>(_ query: String, _ variables: [String: Any]) async throws -> T {
        do {
            return try await authorized(query, variables)
        } catch where TrackmanAuth.isTransient(error) {
            try await Task.sleep(nanoseconds: 1_000_000_000)
            return try await authorized(query, variables)
        }
    }

    private func authorized<T: Decodable>(_ query: String, _ variables: [String: Any]) async throws -> T {
        do {
            return try await send(query, variables, token: try await auth.accessToken())
        } catch let TrackmanError.http(status, _) where status == 401 {
            return try await send(query, variables, token: try await auth.accessToken(forceRefresh: true))
        }
    }

    private func send<T: Decodable>(_ query: String, _ variables: [String: Any], token: String) async throws -> T {
        var req = URLRequest(url: URL(string: TrackmanConfig.graphQLEndpoint)!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["query": query, "variables": variables])
        let (body, response) = try await session.data(for: req)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw TrackmanError.http(status, String(data: body, encoding: .utf8) ?? "")
        }
        return try Self.decodeResponse(body)
    }

    /// Unwraps `{ data, errors }`. Exposed for tests.
    nonisolated static func decodeResponse<T: Decodable>(_ body: Data) throws -> T {
        let env: GraphQLEnvelope<T>
        do {
            env = try decoder.decode(GraphQLEnvelope<T>.self, from: body)
        } catch {
            #if DEBUG
            // Debug builds only: the body is account data.
            print("TrackMan decode error: \(error)\n\(String(data: body, encoding: .utf8) ?? "")")
            #endif
            throw error
        }
        if let data = env.data, env.errors?.isEmpty ?? true { return data }
        if let message = env.errors?.first?.message {
            if message.localizedCaseInsensitiveContains("not authorized") { throw TrackmanError.http(401, message) }
            throw TrackmanError.api(message)
        }
        guard let data = env.data else { throw TrackmanError.api("empty response") }
        return data
    }

    nonisolated static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .custom { decoder in
            let raw = try decoder.singleValueContainer().decode(String.self)
            guard let date = parseDate(raw) else {
                throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                        debugDescription: "Unreadable date \(raw)"))
            }
            return date
        }
        return d
    }()

    /// ISO 8601 with or without fractional seconds; no zone means UTC.
    nonisolated static func parseDate(_ raw: String) -> Date? {
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        if let d = withFraction.date(from: raw) ?? plain.date(from: raw) { return d }
        let zoned = raw + "Z"
        return withFraction.date(from: zoned) ?? plain.date(from: zoned)
    }
}
