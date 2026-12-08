import Foundation

/// Turns one TrackMan activity into golf log numbers. Pure, so it's tested
/// with fixtures. The log form opens with these filled in; anything the
/// import can't work out (greens on a practice session, penalties) stays
/// blank to type in.
enum TrackmanImport {
    static let mph = 2.236_936     // per m/s
    static let yards = 1.093_613   // per m
    static let feet = 3.280_84     // per m

    /// Half of the Fairway Finder's 35-yard fairway, in metres.
    static let halfFairway = 17.5 / yards
    /// Approach work starts at 125 yards.
    static let approachMin = 125 / yards

    /// Which golf session the activity most likely was.
    static func guessSession(_ d: TrackmanActivityDetail) -> String {
        switch d.typename {
        case "CoursePlayActivity": return GolfPlan.course.id
        case "CombineTestActivity": return GolfPlan.irons.id
        default:
            let clubs = (d.strokes ?? []).compactMap(\.club)
            let long = clubs.filter(isDriver).count + clubs.filter(isFairwayWood).count
            return !clubs.isEmpty && long * 2 >= clubs.count ? GolfPlan.driver.id : GolfPlan.irons.id
        }
    }

    /// The log note an import starts with: the activity, the shot count,
    /// and for a round the course, so scores from different courses can be
    /// told apart later.
    static func summary(_ d: TrackmanActivityDetail, label: String) -> String {
        var parts = ["TrackMan \(label)"]
        if let name = d.course?.displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            parts.append(name)
        }
        if let strokes = d.strokes, !strokes.isEmpty { parts.append("\(strokes.count) shots") }
        return parts.joined(separator: " · ")
    }

    /// Values keyed by `GolfMetric.id` for the given session.
    static func values(_ d: TrackmanActivityDetail, for sessionID: String) -> [String: Double] {
        var v: [String: Double] = [:]
        let strokes = (d.strokes ?? []).filter { $0.measurement != nil }

        switch sessionID {
        case GolfPlan.driver.id:
            let drives = strokes.filter { isDriver($0.club ?? "") }.compactMap(\.measurement)
            let woods = strokes.filter { ($0.club ?? "").caseInsensitiveCompare("3Wood") == .orderedSame }
                .compactMap(\.measurement)
            v["ballSpeed"] = drives.compactMap(\.ballSpeed).max().map { round($0 * mph, 1) }
            v["topSpeed"] = drives.compactMap(\.clubSpeed).max().map { round($0 * mph, 1) }
            v["smash"] = average(drives.compactMap(\.smashFactor)).map { round($0, 2) }
            v["avgCarry"] = average(drives.compactMap(\.carry)).map { ($0 * yards).rounded() }
            v["woodCarry"] = average(woods.compactMap(\.carry)).map { ($0 * yards).rounded() }
            let sides = drives.compactMap { $0.totalSide ?? $0.carrySide ?? $0.side }
            if !sides.isEmpty {
                v["drives"] = Double(sides.count)
                v["fairways"] = Double(sides.filter { abs($0) <= halfFairway }.count)
            }

        case GolfPlan.irons.id:
            if let score = d.score { v["combine"] = round(score, 1) }
            let misses = strokes.compactMap { s -> Double? in
                guard let target = s.targetDistance, target >= approachMin,
                      let m = s.measurement, let along = m.total ?? m.carry else { return nil }
                let side = m.totalSide ?? m.carrySide ?? m.side ?? 0
                return (pow(along - target, 2) + pow(side, 2)).squareRoot()
            }
            if !misses.isEmpty {
                v["attempts"] = Double(misses.count)
                v["proximity"] = round(average(misses)! * feet, 1)
            }

        case GolfPlan.course.id:
            if let card = d.scorecard {
                v["toPar"] = card.toPar.map(Double.init)
                v["holes"] = card.numberOfHolesPlayed.map(Double.init)
                v["fairways"] = card.stat?.fairwayHitFairway.map(Double.init)
                v["greens"] = card.stat?.greenInRegulation.map(Double.init)
                if let s = card.stat, s.doubleBogeys != nil || s.tripleBogeysOrWorse != nil {
                    v["doubles"] = Double((s.doubleBogeys ?? 0) + (s.tripleBogeysOrWorse ?? 0))
                }
            }

        default:
            break
        }
        return v
    }

    static func isDriver(_ club: String) -> Bool { club.caseInsensitiveCompare("Driver") == .orderedSame }

    static func isFairwayWood(_ club: String) -> Bool {
        club.range(of: "Wood", options: .caseInsensitive) != nil
    }

    private static func average(_ xs: [Double]) -> Double? {
        xs.isEmpty ? nil : xs.reduce(0, +) / Double(xs.count)
    }

    private static func round(_ x: Double, _ places: Int) -> Double {
        let p = pow(10, Double(places))
        return (x * p).rounded() / p
    }
}
