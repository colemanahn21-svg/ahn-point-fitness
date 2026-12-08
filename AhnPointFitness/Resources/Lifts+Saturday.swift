import Foundation

extension Programme {
    static let saturday = DayContent(
        day: .sat,
        title: "Sat · Athletic Conditioning + Abs",
        subtitle: "70 min · Complete Athlete · Turf",
        tag: .abs,
        sections: [
            .warmupBlock(label: "A. Dynamic Warm-Up on the Turf (6 min)", items: [
                .init("sat-w1", "High Knees · length of the turf"),
                .init("sat-w2", "Butt Kicks · length of the turf"),
                .init("sat-w3", "Lateral Shuffle · length of the turf, each direction"),
                .init("sat-w4", "Carioca · length of the turf, each direction"),
                .init("sat-w5", "A-Skip · length of the turf"),
                .init("sat-w6", "Spiderman Lunge + Reach · 8/side")
            ]),
            .groups([
                GroupBlock(label: "B. Plyometrics (8 min)", labelColor: .orange, exercises: [
                    .init("sat-b1", "B1. Box Jump (step down)", ["3×5", "Explosive", "45s"],
                          "Concentric-only power. Step down: no eccentric impact before Monday. Full hip extension at top. No box free? Squat jump for max height, same sets.",
                          logAs: .name("Box Jump")),
                    .init("sat-b2", "B2. Lateral Bound (stick 2s)", ["3×5/side", "Explosive", "45s"],
                          "Single-leg lateral power across the turf. The dodge-and-cut pattern from lacrosse. Hold the landing.",
                          logAs: .name("Lateral Bound")),
                    .init("sat-b3", "B3. Battle Rope Rotational Slam", ["3×6/side", "Explosive", "45s"],
                          "Athletic stance, both ropes, rotate through hips and torso and slam them down beside the lead foot. The shot and pass mechanic; replaces the med ball slam because the gym's balls bounce. Golf: load the trail hip, keep the head behind the ropes, finish on the lead leg with the trail heel up.",
                          logAs: .name("Battle Rope Rotational Slam"))
                ])
            ]),
            .conditioningCircuit(
                title: "⬇ Conditioning Circuit · 16 min ⬇",
                heading: "3 Rounds — no rest between exercises, 90s rest between rounds",
                body: "250m Row → 10 DB Goblet Squats → 10 DB Swings → 10 Push-Ups → 30s Plank → 250m Row",
                footer: "One DB on the turf beside your rower, so every station is a step away. ~4 min work + 90s rest per round. HR: 140–160 bpm. Submaximal: short sentences, not a conversation."
            ),
            .groups([
                GroupBlock(label: "D. Loaded Carry Complex · Turf (8 min)", exercises: [
                    .init("sat-d1", "D1. Farmer's Carry (heavy DBs)", ["2× down + back", "45s rest"],
                          "Heaviest you can hold. Grip, core, traps. Walk fast, stay tall.",
                          logAs: .name("Farmer's Carry")),
                    .init("sat-d2", "D2. Overhead Carry (single DB)", ["2× down + back/side", "45s rest"],
                          "One arm locked overhead. Shoulder stability, obliques, thoracic extension.",
                          logAs: .name("Overhead Carry")),
                    .init("sat-d3", "D3. Bear Crawl", ["2× down + back", "45s rest"],
                          "Forward one way, backward on the return. Knees 2\" off the ground. No machine can replicate this.",
                          logAs: .name("Bear Crawl"))
                ])
            ]),
            .abCircuit(
                title: "⬇ Ab Circuit on Turf (1 DB + 1 plate) ⬇",
                groupLabel: "E. Ab Circuit · TURF · 2 Rounds · No rest between",
                items: [
                    .init("sat-e1", "E1. Plate Halo", ["8/direction", "Controlled"],
                          "Hold a plate at chest, circle it around your head slowly. Anti-extension + shoulder stability + oblique bracing. Sets up the rest of the circuit.",
                          logAs: .notLogged),
                    .init("sat-e2", "E2. DB Russian Twist (feet elevated)", ["20 total", "Controlled"],
                          "Feet off floor, DB at chest, rotate side to side. Oblique + anti-gravity demand.",
                          logAs: .notLogged),
                    .init("sat-e3", "E3. Side Plank + DB Pull-Through", ["8/side", "Controlled"],
                          "Side plank on forearm, feet stacked, DB on the floor in front of the chest. Reach the top arm under the body, drag the DB across, then back. Hips stay UP. Obliques, QL, glute med, plus anti-rotation under load. Self-limiting: if your hips drop, you stop.",
                          logAs: .notLogged),
                    .init("sat-e4", "E4. Plate Sit-Up + Overhead Press", ["12-15", "2-0-1-0"],
                          "Sit-up with plate on chest, press plate overhead at top. Full rectus flexion + anterior chain tie-in.",
                          logAs: .notLogged),
                    .init("sat-e5", "E5. Suitcase Hold (heavy DB)", ["30s/side", "Brace"],
                          "One heavy DB at your side, stand tall, brace everything. Anti-lateral flexion isometric. 60s rest → Round 2.",
                          logAs: .notLogged)
                ]
            ),
            .saunaNote("SAUNA: 15 min after the session or tonight. Heat acclimation improves plasma volume, which supports the VO2max goal."),
            .stretchLink
        ]
    )
}
