import Foundation

extension Programme {
    static let tuesday = DayContent(
        day: .tue,
        title: "Tue · Legs",
        subtitle: "~75 min · Turf → Back Room → Turf",
        tag: .abs,
        sections: [
            .mobilityPrimer(
                dividerTitle: "⬇ Mobility Primer · 5 min ⬇",
                label: "Warm-Up · Preps Hips + T-Spine for Squats + Rotational Work",
                items: [
                    .init("tue-mp1", "Leg Swings (front/back + side/side) · 10 each direction"),
                    .init("tue-mp2", "World's Greatest Stretch · 3/side"),
                    .init("tue-mp3", "90/90 Hip Switch · 8 transitions with 3s hold"),
                    .init("tue-mp4", "Band Glute Bridge (band above knees) · 2×15 (glute med activation)"),
                    .init("tue-mp8", "Bodyweight Squat to Depth Hold · 2×5 with 2s pause")
                ]
            ),
            .groups([
                GroupBlock(label: "Power Primer · 5 min · Turf", labelColor: .orange, exercises: [
                    .init("tue-p1", "P1. Battle Rope Rotational Slam", ["3×5/side", "Max effort", "30s"],
                          "Athletic stance, both ropes in hand. Load the trail hip, then rotate and slam both ropes down beside the lead foot. Same rotational power and hip-shoulder separation as the med ball slam it replaces; the gym's balls bounce, the ropes don't. Golf: keep the head behind the ropes and finish on the lead leg with the trail heel up, the same finish as a full swing.",
                          logAs: .notLogged),
                    .init("tue-p2", "P2. Squat Jump", ["3×5", "Max effort", "30s"],
                          "Quarter squat, jump as high as you can, land soft and reset each rep. Primes the legs for the squat that follows: more force on the first working set, not fatigue.",
                          logAs: .notLogged)
                ]),
                GroupBlock(label: "Squat rack · same bar for A and B", exercises: [
                    .init("tue-a", "A. Barbell Back Squat", ["4×5-7", "3-1-1-0", "120s"],
                          "High-bar, upright torso, full depth. Safeties just below the bottom position: there's no spotter. Brace hard, controlled eccentric, no bounce. Full 120s rest; heavy strength work is protected, heart rate comes from everything after.",
                          logAs: .name("Barbell Back Squat")),
                    .init("tue-b", "B. Romanian Deadlift", ["4×8-10", "3-1-1-0", "75s"],
                          "Primary posterior chain builder, same bar out of the rack. Heavy eccentric for hamstrings; balances the squat's quad bias.",
                          logAs: .name("Romanian Deadlift"))
                ]),
                GroupBlock(label: "Superset C · No rest C1→C2 · 75s after pair · Leg curl machine", exercises: [
                    .init("tue-c1", "C1. DB Reverse Lunge", ["3×10/leg", "2-0-1-0", "→ C2"],
                          "Step back, not forward, and stay in place: no walking room in this gym. Unilateral quad/glute work that addresses imbalances, and easier on the knees than walking lunges. Do it with the DBs beside the leg curl, then straight to C2.",
                          logAs: .name("DB Reverse Lunge")),
                    .init("tue-c2", "C2. Leg Curl", ["3×10-12", "3-1-1-0", "75s"],
                          "Isolated knee-flexion hamstring work. Quads recover while hamstrings work. Rest 75s after the pair.",
                          logAs: .name("Leg Curl"))
                ]),
                GroupBlock(label: "Superset D · No rest D1→D2 · 60s after pair · Plate-loaded leg press", exercises: [
                    .init("tue-d1", "D1. Leg Press (standard foot placement)", ["3×12-15", "3-1-1-0", "→ D2"],
                          "Quad-emphasis volume with zero spinal load. Feet shoulder-width, lower on the platform.",
                          logAs: .name("Leg Press")),
                    .init("tue-d2", "D2. Leg Press Calf Press", ["4×12-15", "2-2-1-0", "60s"],
                          "Same sled: balls of the feet on the bottom edge of the platform, knees straight, full stretch with a 2s pause at the bottom. Heavier than any DB calf raise and you never leave the machine. Do the 4th set after the last round.",
                          logAs: .name("Leg Press Calf Press"))
                ])
            ]),
            .abCircuit(
                title: "⬇ Grab 1 DB + 1 Plate → Turf ⬇",
                groupLabel: "Ab Circuit · TURF · 2 Rounds · No rest between",
                items: [
                    .init("tue-e1", "E1. Plate Crunch (lying, knees bent)", ["15", "2-0-1-0"],
                          "Pure rectus abdominis flexion. Knees bent, feet flat = hip flexors stay neutral. Post-leg-day friendly.",
                          logAs: .notLogged),
                    .init("tue-e2", "E2. Plate Russian Twist (feet elevated)", ["20 total", "1-0-1-0"],
                          "Plate at chest, feet off the floor, rotate side to side touching the plate to the turf. Oblique rotation + anti-gravity.",
                          logAs: .notLogged),
                    .init("tue-e3", "E3. Plate Dead Bug", ["10/side", "2-1-2-0"],
                          "Hold plate at arm's length over chest. Alternate opposite arm/leg extensions. Anti-extension + contralateral coordination. Slow and controlled, hip flexors stay passive.",
                          logAs: .notLogged),
                    .init("tue-e4", "E4. DB Woodchop (half-kneel, no cable)", ["10/side", "Explosive concentric"],
                          "Half-kneeling on turf, both hands on one DB held at hip. Swing DB up and across body like chopping wood. Rotational power without leaving the turf. Golf: half-kneeling keeps the pelvis still, so the chest has to do the turning, the thoracic rotation your swing is short on.",
                          logAs: .notLogged),
                    .init("tue-e5", "E5. Side Plank + Hip Dip", ["10 dips/side", "Controlled"],
                          "Side plank position, dip hip toward floor, drive back up. Anti-lateral flexion + oblique burn.",
                          logAs: .notLogged),
                    .init("tue-e6", "E6. DB Swing (hip hinge)", ["15", "Explosive"],
                          "Heart-rate spike station. Hold one DB by the head with both hands. Powerful hip snap, arms relaxed, glutes finish the rep. Pushes the circuit into Zone 3 without loading tired quads. 60s rest → Round 2.",
                          logAs: .notLogged)
                ]
            ),
            .saunaNote("SAUNA: 15 min tonight, right before the stretch. Best sauna day of the week: flushes the legs, and warm tissue stretches further."),
            .stretchLink
        ]
    )
}
