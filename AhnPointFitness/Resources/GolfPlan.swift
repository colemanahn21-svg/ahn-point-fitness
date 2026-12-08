import Foundation

// MARK: - Shapes

/// One TrackMan session: a 60-minute booked slot that works on one or two
/// things. The Golf tab shows these for reference; logging is optional and
/// any field may be left blank.
struct GolfSession: Identifiable {
    let id: String
    let name: String
    let focus: String
    /// Days it's planned for. Golf sits on days without a lift, plus Friday
    /// or Saturday for the course day; it never replaces cardio.
    let days: [ProgrammeDay]
    let dayLabel: String
    let why: String
    /// The core hour. `GolfPlanTests` keeps the minutes at 60 or less.
    let blocks: [GolfBlock]
    /// What to add when the slot runs to 90 minutes.
    let extra: GolfBlock
    let metrics: [GolfMetric]
    let trends: [GolfTrend]

    var minutes: Int { blocks.reduce(0) { $0 + $1.minutes } }
}

struct GolfBlock: Identifiable {
    let id: String
    let title: String
    let minutes: Int
    let drills: [ExerciseDef]
}

/// A number typed in after a session. Stored by `id` in `GolfLog.values`,
/// so renaming an id orphans what's already logged under it.
struct GolfMetric: Identifiable {
    let id: String
    let label: String
    let unit: String
    let decimals: Int
    var allowsNegative = false
}

/// A line on the Golf tab's trend chart, computed from one log.
struct GolfTrend: Identifiable {
    let id: String
    let label: String
    let unit: String
    let decimals: Int
    let lowerIsBetter: Bool
    let value: (GolfLog) -> Double?
}

// MARK: - The plan

enum GolfPlan {
    static var sessions: [GolfSession] { [irons, driver, course] }

    static func session(id: String) -> GolfSession? {
        sessions.first { $0.id == id }
    }

    static func session(for day: ProgrammeDay) -> GolfSession? {
        sessions.first { $0.days.contains(day) }
    }

    static let weekNote = "Not every week goes to plan. Do what fits and log what you do. Only one session this week? Irons 125+: it's where the 82s turn into 79s. Golf never replaces cardio."

    static let beforeTheHour = "Before the slot starts: Pre-Round Dynamic, then 10 easy wedges if the bay is free. The hour below starts after that."

    // MARK: Irons 125+

    static let irons = GolfSession(
        id: "irons",
        name: "Irons 125+",
        focus: "Start line + shape",
        days: [.wed],
        dayLabel: "Wed",
        why: "Greens from 125+ are where the 82-87 rounds come from. Distance isn't the problem; start line and curve are. One variable all hour: the face. Every ball gets a called shape and a target.",
        blocks: [
            GolfBlock(id: "irons-1", title: "1. Dial In", minutes: 5, drills: [
                .init("irons-1a", "Stock 7-Iron", ["10 balls", "One flag", "Note face + path"],
                      "Hit your normal shot at one flag. Watch Face Angle, Club Path and Face to Path. These are today's reference numbers for the ladder, so don't fix anything yet.")
            ]),
            GolfBlock(id: "irons-2", title: "2. Shape Ladder", minutes: 25, drills: [
                .init("irons-2a", "Draw", ["Path +3 to +5°", "Face to path −2 to −4°", "Starts right of the flag"],
                      "TrackMan signs, right-handed: positive path is in-to-out, and a negative face to path means the face is closed to the path, so the ball curves left. Start line comes mostly from the face, so aim the face just right of the flag and let the path bring it back."),
                .init("irons-2b", "Fade", ["Path −3 to −5°", "Face to path +2 to +4°", "Starts left of the flag"],
                      "The mirror image. A controlled fade is a face only 2-4° open to the path; the old slice was 8 or more. It's the safe shot to a right pin."),
                .init("irons-2c", "Alternate Every Ball", ["9-, 7-, 5-iron", "8 balls each", "Call it out loud"],
                      "Draw, fade, draw, working down the bag. Two misses in a row outside the window? Hit one stock shot, then pick the ladder back up. Count the balls that finish inside the window; that count matters more than any one good shot.")
            ]),
            GolfBlock(id: "irons-3", title: "3. Test", minutes: 15, drills: [
                .init("irons-3a", "Approach or Bullseye", ["125-200 yd", "Distance changes every ball", "Log avg proximity"],
                      "One ball per target, full routine every time. This is the score: write down the average proximity in feet from the summary.")
            ]),
            GolfBlock(id: "irons-4", title: "4. Play", minutes: 15, drills: [
                .init("irons-4a", "Random Fairway Spots to Greens", ["125-200 yd", "One ball each", "Log greens hit"],
                      "Pin left: draw. Pin right: fade. Middle: stock. Call it, commit, hit. Log greens hit out of attempts.")
            ])
        ],
        extra: GolfBlock(id: "irons-x", title: "If You Get 90 Minutes", minutes: 30, drills: [
            .init("irons-xa", "TrackMan Combine", ["~30 min", "Every 4-6 weeks", "Log the score"],
                  "Scored shots from wedge distance to driver. It shows whether the shape work holds up when every ball counts. Once a month is plenty.")
        ]),
        metrics: [
            GolfMetric(id: "proximity", label: "Avg proximity", unit: "ft", decimals: 1),
            GolfMetric(id: "greens", label: "Greens hit", unit: "", decimals: 0),
            GolfMetric(id: "attempts", label: "Attempts", unit: "", decimals: 0),
            GolfMetric(id: "combine", label: "Combine score", unit: "", decimals: 1)
        ],
        trends: [
            GolfTrend(id: "greenPct", label: "Greens hit", unit: "%", decimals: 0, lowerIsBetter: false) { log in
                guard let hit = log.values["greens"], let tries = log.values["attempts"], tries > 0 else { return nil }
                return hit / tries * 100
            },
            GolfTrend(id: "proximity", label: "Avg proximity", unit: "ft", decimals: 1, lowerIsBetter: true) {
                $0.values["proximity"]
            },
            GolfTrend(id: "combine", label: "Combine", unit: "", decimals: 1, lowerIsBetter: false) {
                $0.values["combine"]
            }
        ]
    )

    // MARK: Driver

    static let driver = GolfSession(
        id: "driver",
        name: "Driver",
        focus: "Strike + speed",
        days: [.sun],
        dayLabel: "Sun",
        why: "At 100-105 mph, 275-280 is about what that speed should give. A centred, higher-launching, lower-spinning strike is worth about 285-290 without any new speed. 300 needs about 110 mph, and that comes slowly: from the speed sets here plus the power work on lift days.",
        blocks: [
            GolfBlock(id: "driver-1", title: "1. Dial In", minutes: 5, drills: [
                .init("driver-1a", "Driver Baseline", ["8 balls", "Stock swing", "Note smash, AoA, spin"],
                      "Note Smash Factor, Attack Angle, Launch Angle, Spin Rate and Carry. Check Impact Location too: heel and toe strikes cost more distance than anything else.")
            ]),
            GolfBlock(id: "driver-2", title: "2. Launch Tuning", minutes: 20, drills: [
                .init("driver-2a", "Tee Height + Ball Position", ["One change at a time", "5 balls per change"],
                      "Half the ball above the crown, ball off the lead heel, trail shoulder low at address. Change one thing, hit 5, read the numbers, keep it or undo it."),
                .init("driver-2b", "Launch Targets", ["Attack angle +2 to +5°", "Smash 1.48+", "Launch 13-15°", "Spin 2,200-2,700"],
                      "Hitting up with a centred strike launches higher with less spin, which is free carry. If smash is under 1.45, fix strike before chasing anything else.")
            ]),
            GolfBlock(id: "driver-3", title: "3. Speed Sets", minutes: 15, drills: [
                .init("driver-3a", "Max-Intent Swings", ["3×5", "60-90s rest", "Ignore dispersion"],
                      "Swing as hard as you can without falling over. No swing thoughts. Rest fully so every swing is a real max. Log the top club speed.")
            ]),
            GolfBlock(id: "driver-4", title: "4. Fairway Finder", minutes: 20, drills: [
                .init("driver-4a", "14 Drives, One Fairway", ["35-yd fairway", "Alternate draw / fade", "Log fairways"],
                      "Pick a target and picture a 35-yard fairway around it. Call the shape every ball, same as the irons. 14 balls is a round's worth of tee shots. Log fairways and average carry.")
            ])
        ],
        extra: GolfBlock(id: "driver-x", title: "If You Get 90 Minutes", minutes: 30, drills: [
            .init("driver-xa", "Play 9 Holes", ["Driver on every par 4 and 5", "Log it as a Course Day"],
                  "Puts the new launch numbers on a real hole with a real miss to avoid.")
        ]),
        metrics: [
            GolfMetric(id: "topSpeed", label: "Top club speed", unit: "mph", decimals: 1),
            GolfMetric(id: "avgCarry", label: "Avg carry", unit: "yd", decimals: 0),
            GolfMetric(id: "smash", label: "Avg smash", unit: "", decimals: 2),
            GolfMetric(id: "fairways", label: "Fairways (of 14)", unit: "", decimals: 0)
        ],
        trends: [
            GolfTrend(id: "topSpeed", label: "Top club speed", unit: "mph", decimals: 1, lowerIsBetter: false) {
                $0.values["topSpeed"]
            },
            GolfTrend(id: "avgCarry", label: "Avg carry", unit: "yd", decimals: 0, lowerIsBetter: false) {
                $0.values["avgCarry"]
            },
            GolfTrend(id: "fairways", label: "Fairways of 14", unit: "", decimals: 0, lowerIsBetter: false) {
                $0.values["fairways"]
            }
        ]
    )

    // MARK: Course Day

    static let course = GolfSession(
        id: "course",
        name: "Course Day",
        focus: "Play it, score it",
        days: [.fri, .sat],
        dayLabel: "Fri or Sat",
        why: "The test for the other two sessions. Breaking 80 means +8 or better over 18, so +4 or better per 9. Same calls as practice: shape by the pin, driver where it fits.",
        blocks: [
            GolfBlock(id: "course-1", title: "1. Ladder", minutes: 10, drills: [
                .init("course-1a", "One Ball per Club", ["Wedge → driver", "Then 3 draws + 3 fades, 7-iron"],
                      "Wedge, 9, 7, 5, wood, driver. Then both shapes, so they're already in your hands before the first tee.")
            ]),
            GolfBlock(id: "course-2", title: "2. Nine Holes", minutes: 45, drills: [
                .init("course-2a", "Play Nine", ["Performance Center course", "Your usual tees", "Gimme inside 8 ft"],
                      "Sim putting tells you nothing, so take a gimme inside 8 ft and two putts outside it (or the sim's auto-putt). Full routine every shot. From 125+, pick the shape that works away from trouble, then commit.")
            ]),
            GolfBlock(id: "course-3", title: "3. Review", minutes: 5, drills: [
                .init("course-3a", "Log It in the Bay", ["Score to par", "Fairways + greens", "One costly miss"],
                      "Log before you leave. In the note, write the one shot that cost the most and which session it belongs to.")
            ])
        ],
        extra: GolfBlock(id: "course-x", title: "If You Get 90 Minutes", minutes: 30, drills: [
            .init("course-xa", "Keep Playing", ["Holes 10-15", "Log holes played"],
                  "Play until the slot ends and log the total. The trend scales your score to per 9.")
        ]),
        metrics: [
            GolfMetric(id: "holes", label: "Holes played", unit: "", decimals: 0),
            GolfMetric(id: "toPar", label: "Score to par", unit: "", decimals: 0, allowsNegative: true),
            GolfMetric(id: "fairways", label: "Fairways hit", unit: "", decimals: 0),
            GolfMetric(id: "greens", label: "Greens hit", unit: "", decimals: 0)
        ],
        trends: [
            GolfTrend(id: "toParPer9", label: "To par per 9", unit: "", decimals: 1, lowerIsBetter: true) { log in
                guard let toPar = log.values["toPar"] else { return nil }
                return toPar * 9 / courseHoles(log)
            },
            GolfTrend(id: "greensPer9", label: "Greens per 9", unit: "", decimals: 1, lowerIsBetter: false) { log in
                guard let greens = log.values["greens"] else { return nil }
                return greens * 9 / courseHoles(log)
            }
        ]
    )

    /// Holes played, defaulting to the planned nine when left blank.
    private static func courseHoles(_ log: GolfLog) -> Double {
        if let h = log.values["holes"], h > 0 { return h }
        return 9
    }
}
