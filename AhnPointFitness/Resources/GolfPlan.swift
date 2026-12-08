import Foundation

// MARK: - Shapes

/// One TrackMan session: a 60-minute booked slot that works on one or two
/// things. The Golf tab shows these for reference; logging is optional and
/// any field may be left blank.
struct GolfSession: Identifiable {
    let id: String
    let name: String
    let focus: String
    /// Days it's planned for. Driver work comes before the Sunday course day;
    /// golf never replaces cardio.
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

/// A short routine done away from the sim (no logging: the driver-day speed
/// sets on TrackMan are the measurement).
struct GolfHomeRoutine {
    let name: String
    let schedule: String
    let minutes: Int
    let why: String
    let drills: [ExerciseDef]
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

    static let weekNote = "Not every week goes to plan. Do what fits and log what you do. Only one session this week? Irons 125+: approach play is the biggest share of the gap between 85 and 79. Golf never replaces cardio."

    static let beforeTheHour = "Before the slot starts: Pre-Round Dynamic, then 10 easy wedges if the bay is free. The hour below starts after that."

    // MARK: Irons 125+

    static let irons = GolfSession(
        id: "irons",
        name: "Irons 125+",
        focus: "Start line + proximity",
        days: [.wed],
        dayLabel: "Wed",
        why: "Approach play is about 40% of the gap between an 80 and a 90 golfer (Broadie), and greens hit predicts score better than fairways (Stagner). Distance isn't the issue; where the ball starts and finishes is. Breaking 80 takes about 8-9 greens a round.",
        blocks: [
            GolfBlock(id: "irons-1", title: "1. Dial In", minutes: 5, drills: [
                .init("irons-1a", "Stock 7-Iron", ["10 balls", "One flag", "Note side + carry spread"],
                      "Normal shot at one flag. Check the side and carry spread on the summary: it shows whether today's misses are left-right or short-long, which sets what the shape block is fixing.")
            ]),
            GolfBlock(id: "irons-2", title: "2. Shapes", minutes: 20, drills: [
                .init("irons-2a", "Draw", ["Path +2 to +4°", "Face 0 to +2°", "Face to path −1 to −2.5°"],
                      "TrackMan signs, right-handed: positive path is in-to-out; face to path is face minus path, and negative curves left. The face sets about 75% of an iron's start line, so it starts just right and turns back 4-9 yards with a 7-iron. Check strike too: a toe hit adds draw on its own."),
                .init("irons-2b", "Fade", ["Path −2 to −4°", "Face 0 to −2°", "Face to path +1 to +2.5°"],
                      "The mirror image: starts just left, falls back 4-9 yards. A heel hit adds fade on its own, so read Impact Location before blaming the face."),
                .init("irons-2c", "Stage It", ["Blocks of 5", "Pairs at 6/10 in window", "Then call it at random"],
                      "7-iron, then 5-iron. Stage 1: five draws, five fades. Once 6 of 10 land in the window, alternate in pairs. Once pairs hold, call the shape at random every ball. Pick a start-line target on the screen, and check face and path every 3-5 balls, not after every shot.")
            ]),
            GolfBlock(id: "irons-3", title: "3. Test", minutes: 35, drills: [
                .init("irons-3a", "Random Fairway Spots or Approach", ["125-200 yd", "Never the same club twice in a row", "Full routine"],
                      "Random distances, one ball each, call the shape by the pin. Your own first few sessions are the benchmark: sim lies are perfect, so on-course numbers don't compare. Aim to cut your baseline proximity by 15-20% over 8 weeks."),
                .init("irons-3b", "Photo the Summary", ["Before the slot ends", "Log it after"],
                      "Snap the session summary so logging doesn't eat the hour. Log average proximity and greens out of attempts; put which way the misses went (short, long, left, right) in the note.")
            ])
        ],
        extra: GolfBlock(id: "irons-x", title: "If You Get 90 Minutes", minutes: 30, drills: [
            .init("irons-xa", "More Random Approach", ["Same rules", "125-200 yd"],
                  "Extend the test block. Every 4-6 weeks, a TrackMan Combine replaces the whole session (about 45 minutes, scored 0-100); log its score. It covers wedges and driver too, so it tracks the whole long game, not just 125+.")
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

    // MARK: Driver + 3-wood

    static let driver = GolfSession(
        id: "driver",
        name: "Driver + 3-Wood",
        focus: "Distance + fairways",
        days: [.fri, .sat],
        dayLabel: "Fri or Sat",
        why: "At 100-105 mph a good strike carries about 250-260 and totals 275-290. Your best (275-280) is right there, so the 265 average is most likely strike consistency; the baseline block tells you which. A 240 3-wood is normal for your speed. 300 needs about 110 mph: that comes from the home speed sessions, and the speed sets here measure it.",
        blocks: [
            GolfBlock(id: "driver-1", title: "1. Baseline", minutes: 5, drills: [
                .init("driver-1a", "5 Drives", ["Stock swing", "Ball speed + smash"],
                      "Smash under 1.45, or a wide spread, means strike. Smash 1.47+ but spin over 2,700 or launch under 12° means launch. Check Impact Location either way.")
            ]),
            GolfBlock(id: "driver-2", title: "2. Speed Sets", minutes: 10, drills: [
                .init("driver-2a", "Max-Intent Drives", ["3×5", "60-90s rest", "Ignore dispersion"],
                      "While you're fresh. As hard as you can without falling over, no swing thoughts. Log peak ball speed and top club speed: this is the weekly speed test for the home work. Keep it on the same day each week (Friday after Friday's lift and Saturday after Saturday's conditioning aren't the same legs), or the numbers won't compare.")
            ]),
            GolfBlock(id: "driver-3", title: "3. 3-Wood", minutes: 15, drills: [
                .init("driver-3a", "Tee vs Mat", ["5 off a low tee", "10 off the mat", "Log carry"],
                      "If off the mat carries 10+ yards less than off the tee, it's a steep or thin strike off the deck: sweep it. If both are short, it's loft, head or shaft, which a fitting fixes, not practice. The mat forgives fat strikes, so turf will be worse."),
                .init("driver-3b", "3-Wood Targets", ["Launch 13-15°", "Spin 3,100-3,800", "Attack angle 0 to −2°", "Smash 1.45+"],
                      "Sweep it off the deck. A descending blow costs carry with a fairway wood.")
            ]),
            GolfBlock(id: "driver-4", title: "4. Fairway Finder", minutes: 30, drills: [
                .init("driver-4a", "One Shape Off the Tee", ["18-20 drives", "Stock shape only", "35-yd fairway"],
                      "Picture a new hole every ball, full routine. Own one shape with the driver: switching shapes off the tee is where double-crosses come from. Driver targets: launch 13-16°, spin 2,000-2,500, attack angle +2 to +5°, face to path ±1 to ±2°."),
                .init("driver-4b", "3-Wood on Tight Holes", ["3-4 balls", "Same fairway"],
                      "The tee shot you'll hit when driver brings trouble in."),
                .init("driver-4c", "Photo the Summary", ["Carry, not total", "Log it after"],
                      "Snap the session summary before the slot ends. Log peak ball speed, top club speed, smash, driver and 3-wood carry, and fairways out of drives; note any penalty-level misses. Total depends on the sim's firmness setting, so carry and ball speed are the honest numbers.")
            ])
        ],
        extra: GolfBlock(id: "driver-x", title: "If You Get 90 Minutes", minutes: 30, drills: [
            .init("driver-xa", "Play 9 Holes", ["Driver or 3-wood by the hole", "Log it as a Course Day"],
                  "Puts the tee-shot choice on real holes.")
        ]),
        metrics: [
            GolfMetric(id: "ballSpeed", label: "Peak ball speed", unit: "mph", decimals: 1),
            GolfMetric(id: "topSpeed", label: "Top club speed", unit: "mph", decimals: 1),
            GolfMetric(id: "smash", label: "Avg smash", unit: "", decimals: 2),
            GolfMetric(id: "avgCarry", label: "Driver avg carry", unit: "yd", decimals: 0),
            GolfMetric(id: "woodCarry", label: "3-wood avg carry", unit: "yd", decimals: 0),
            GolfMetric(id: "fairways", label: "Fairways hit", unit: "", decimals: 0),
            GolfMetric(id: "drives", label: "Drives", unit: "", decimals: 0)
        ],
        trends: [
            GolfTrend(id: "ballSpeed", label: "Peak ball speed", unit: "mph", decimals: 1, lowerIsBetter: false) {
                $0.values["ballSpeed"]
            },
            GolfTrend(id: "avgCarry", label: "Driver carry", unit: "yd", decimals: 0, lowerIsBetter: false) {
                $0.values["avgCarry"]
            },
            GolfTrend(id: "woodCarry", label: "3-wood carry", unit: "yd", decimals: 0, lowerIsBetter: false) {
                $0.values["woodCarry"]
            },
            GolfTrend(id: "fairwayPct", label: "Fairways", unit: "%", decimals: 0, lowerIsBetter: false) { log in
                guard let hit = log.values["fairways"], let tries = log.values["drives"], tries > 0 else { return nil }
                return hit / tries * 100
            }
        ]
    )

    // MARK: Course Day

    static let course = GolfSession(
        id: "course",
        name: "Course Day",
        focus: "Targets + routine",
        days: [.sun],
        dayLabel: "Sun",
        why: "The test for the other two sessions, played one ball at a time. Breaking 80 on a par 72 means +7 or better (about +3.5 per 9), which usually looks like 8-9 greens and no more than 1-2 doubles. Doubles are where 85s come from.",
        blocks: [
            GolfBlock(id: "course-1", title: "1. Ladder", minutes: 5, drills: [
                .init("course-1a", "One Ball per Club", ["Wedge → driver"],
                      "Wedge, 9, 7, 5, 3-wood, driver. One each, full routine.")
            ]),
            GolfBlock(id: "course-2", title: "2. Play", minutes: 55, drills: [
                .init("course-2a", "Nine Holes, More If Time Allows", ["Performance Center course", "No mulligans", "Full routine"],
                      "One ball, your usual tees. Driver or 3-wood by the hole, stock shape off the tee. Nine solo holes with the putting rule run about 35-45 minutes; keep going until the slot ends and log how many you played."),
                .init("course-2b", "Pick the Target", ["Fat side of the green", "Pin only if 5%+ from the edge"],
                      "DECADE rule: aim where your whole miss pattern scores best. Go at the pin only when it sits at least 5% of the yardage in from the edge (about 8 yards at 160); otherwise aim at the fat side. About 70% of approaches should finish on the fat side."),
                .init("course-2c", "Green Scoring Rule", ["Inside 8 ft: 1 putt", "8-60 ft: 2 putts", "Over 60 ft: 3 putts"],
                      "Sim putting is noise, so score putts by distance instead (set gimmes off or putt it out, then count by the rule). Missed green: play the chip on the sim and count putts by the rule from where it stops. Keeps the score about your long game."),
                .init("course-2d", "Photo the Scorecard", ["Before the slot ends", "Log it after"],
                      "Log score to par, holes, greens, fairways, penalties and doubles. In the note, write the one shot that cost the most and which session fixes it.")
            ])
        ],
        extra: GolfBlock(id: "course-x", title: "If You Get 90 Minutes", minutes: 30, drills: [
            .init("course-xa", "Keep Playing", ["Toward 18", "Log holes played"],
                  "Same rules. The trends scale everything to per 9, so any number of holes compares.")
        ]),
        metrics: [
            GolfMetric(id: "holes", label: "Holes played", unit: "", decimals: 0),
            GolfMetric(id: "toPar", label: "Score to par", unit: "", decimals: 0, allowsNegative: true),
            GolfMetric(id: "fairways", label: "Fairways hit", unit: "", decimals: 0),
            GolfMetric(id: "greens", label: "Greens hit", unit: "", decimals: 0),
            GolfMetric(id: "penalties", label: "Penalties", unit: "", decimals: 0),
            GolfMetric(id: "doubles", label: "Doubles or worse", unit: "", decimals: 0)
        ],
        trends: [
            GolfTrend(id: "toParPer9", label: "To par per 9", unit: "", decimals: 1, lowerIsBetter: true) { log in
                guard let toPar = log.values["toPar"] else { return nil }
                return toPar * 9 / courseHoles(log)
            },
            GolfTrend(id: "greensPer9", label: "Greens per 9", unit: "", decimals: 1, lowerIsBetter: false) { log in
                guard let greens = log.values["greens"] else { return nil }
                return greens * 9 / courseHoles(log)
            },
            GolfTrend(id: "doublesPer9", label: "Doubles per 9", unit: "", decimals: 1, lowerIsBetter: true) { log in
                guard let d = log.values["doubles"] else { return nil }
                return d * 9 / courseHoles(log)
            }
        ]
    )

    /// Holes played, defaulting to the planned nine when left blank.
    private static func courseHoles(_ log: GolfLog) -> Double {
        if let h = log.values["holes"], h > 0 { return h }
        return 9
    }

    // MARK: Home speed

    static let homeSpeed = GolfHomeRoutine(
        name: "Speed at Home",
        schedule: "Mon + Wed evening",
        minutes: 10,
        why: "Speed comes from swinging fast often: protocols that add speed run about 3 times a week with a day off between. Mon and Wed plus the Fri or Sat driver day's speed sets make three, and that day's TrackMan numbers show whether it's working. Not after Tuesday legs, and skip it on a red recovery day.",
        drills: [
            .init("home-1", "Clear the Space", ["Full swing, no ball", "Check the ceiling"],
                  "Speed sticks if you have them. Otherwise your driver held upside down by the head: light, so it moves faster than your real club. Make sure nothing overhead is in range before the first rep."),
            .init("home-2", "Light Club, Max Speed", ["3×5", "Your normal side", "20-30s rest"],
                  "Swing as fast as you can, and make the loudest swoosh happen just past where the ball would be. No positions, no swing thoughts."),
            .init("home-3", "Opposite Side", ["1×5", "Left-handed"],
                  "Speed protocols include swings the other way; it balances the trunk and adds speed on your normal side."),
            .init("home-4", "Step Swings", ["1×5", "Step toward the target as you start down"],
                  "Step the lead foot toward the target as the club changes direction. It teaches the hips to start the downswing, the same sequence as the cable chops.")
        ]
    )
}
