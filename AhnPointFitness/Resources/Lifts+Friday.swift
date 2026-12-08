import Foundation

extension Programme {
    static let friday = DayContent(
        day: .fri,
        title: "Fri · Athletic Upper + Conditioning",
        subtitle: "~65 min · Back Room → Turf",
        tag: .cardio,
        sections: [
            .mobilityPrimer(
                dividerTitle: "⬇ Mobility Primer · 5 min ⬇",
                label: "Warm-Up · Preps Shoulders + T-Spine for Explosive Work",
                items: [
                    .init("fri-mp1", "Cat-Cow · 10 slow reps"),
                    .init("fri-mp2", "Open Book (side-lying) · 8/side with 2s hold"),
                    .init("fri-mp3", "Push-Up + T-Spine Rotation · 5/side"),
                    .init("fri-mp5", "Band Dislocate · 2×10 (shoulder capsule for push press)"),
                    .init("fri-mp6", "Band External Rotation · 2×12/side")
                ]
            ),
            .groups([
                GroupBlock(label: "A. Power Primer · Under the pull-up bar", labelColor: .orange, exercises: [
                    .init("fri-a1", "A1. Med Ball Supine Chest Throw", ["2×8", "Explosive", "30s"],
                          "Take an 8–10 lb ball from the ring to the pull-up bar. Lie on your back, ball at chest, press it straight up as hard as you can, catch, reload, repeat. The plyometric push of a chest pass with no wall needed. Lacrosse passing power.",
                          logAs: .name("Med Ball Supine Throw")),
                    .init("fri-a2", "A2. Explosive Pull-Up", ["2×5", "Explosive", "30s"],
                          "Pull hard enough to briefly release at top. Lat power, the engine behind every check and shot.",
                          logAs: .name("Explosive Pull-Up"))
                ]),
                GroupBlock(label: "Superset B — Heavy Functional · DB rack", exercises: [
                    .init("fri-b1", "B1. SA DB Row (staggered stance)", ["3×8/side", "2-0-1-1", "75s"],
                          "Standing, no bench. Anti-rotation under heavy load. The rack tops out at 70: once 70 is easy, take 3s down and pause 1s at the top.",
                          logAs: .name("SA DB Row (staggered)")),
                    .init("fri-b2", "B2. SA DB Push Press (standing)", ["3×6-8/side", "Explode, 3s down", "75s"],
                          "Full kinetic chain, ground to overhead. Single-arm = massive anti-lateral flexion. 50–70 lb.",
                          logAs: .name("SA DB Push Press"))
                ]),
                GroupBlock(label: "Superset C — Landmine", exercises: [
                    .init("fri-c1", "C1. Landmine Row (single arm)", ["3×10/side", "2-1-1-0", "60s"],
                          "Standing hinge loads posterior chain isometrically while you row, full-body integration.",
                          logAs: .name("Landmine Row")),
                    .init("fri-c2", "C2. Landmine Press (half-kneel)", ["3×10/side", "2-0-1-0", "60s"],
                          "Half-kneeling eliminates compensation. Arced path is shoulder-friendly.",
                          logAs: .name("Landmine Press (half-kneel)"))
                ]),
                GroupBlock(label: "D. Cable Tri-Set — No rest between", exercises: [
                    .init("fri-d1", "D1. Cable Face Pull", ["2×15", "2-1-2-0"],
                          "Posterior shoulder health.",
                          logAs: .name("Cable Face Pull")),
                    .init("fri-d2", "D2. Cable Pallof Press", ["2×10/side", "2-2-1-0"],
                          "Anti-rotation core. Golf: address posture, slight hinge. Resisting the pull is the trunk control that holds spine angle through impact.",
                          logAs: .name("Cable Pallof Press")),
                    .init("fri-d3", "D3. Cable Chop (high-to-low)", ["2×10/side", "2-0-1-0"],
                          "Rotational power. All 3 planes in under 5 min. 60s rest after all three → repeat. Golf: hips start it, arms finish it, head stays still: the downswing order under load.",
                          logAs: .name("Cable Chop"))
                ])
            ]),
            .hiftFinisher(
                title: "⬇ HIFT Finisher · Turf · 10 min ⬇",
                heading: "4 Rounds — 60s rest between rounds",
                body: "10 DB Swings (heaviest) → 8 Push-Ups → 10 Battle Rope Slams → 200m Row",
                footer: "Carry one DB to the turf and claim a rower; everything stays within a few steps. Pull-ups moved out: you already did them in A2. Target ~90s work per round, HR to Zone 3–4 (150–170 bpm)."
            ),
            .stretchLink
        ]
    )
}
