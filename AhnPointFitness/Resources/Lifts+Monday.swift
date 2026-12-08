import Foundation

extension Programme {
    static let monday = DayContent(
        day: .mon,
        title: "Mon · Back + Chest",
        subtitle: "~70 min · Turf → Back Room → Cardio",
        tag: .cardio,
        sections: [
            .mobilityPrimer(
                dividerTitle: "⬇ Mobility Primer · 5 min ⬇",
                label: "Warm-Up · Preps Shoulders + T-Spine for Pressing/Pulling",
                items: [
                    .init("mon-mp1", "Cat-Cow · 10 slow reps"),
                    .init("mon-mp2", "Open Book (side-lying) · 8/side with 2s hold"),
                    .init("mon-mp3", "Band Pull-Apart · 2×20 (rear delts + scapular retraction)"),
                    .init("mon-mp5", "Band Dislocate (wide grip, overhead) · 2×10 (shoulder capsule)"),
                    .init("mon-mp7", "Band External Rotation · 2×12/side (teres minor + infraspinatus)")
                ]
            ),
            .groups([
                GroupBlock(label: "Power Primer · 5 min · Turf", labelColor: .orange, exercises: [
                    .init("mon-p1", "P1. Plyo Push-Up", ["3×5", "Max effort", "30s"],
                          "Explosive push so the hands leave the floor, land soft, straight into the next rep. Wakes up the chest and triceps for the bench before any load goes on the bar.",
                          logAs: .notLogged),
                    .init("mon-p2", "P2. Battle Rope Double-Arm Slam", ["3×8", "Max effort", "30s"],
                          "Both ropes overhead, then slam them into the floor as hard as you can. Lats and trunk fire as one unit, the same chain the rows train. Heart rate is up before you walk to the back room.",
                          logAs: .notLogged)
                ]),
                GroupBlock(label: "Superset A · No rest A1→A2 · 90s after pair · Squat rack", exercises: [
                    .init("mon-a1", "A1. Barbell Bench Press", ["4×6-8", "3-1-1-0", "→ A2"],
                          "Primary horizontal push. Heavy compound for chest mass. Bench inside the squat rack with the safeties set just below chest height: there's no spotter. Antagonist paired with row, so go straight to A2 with no rest; the pairing rests each muscle while keeping heart rate up.",
                          logAs: .name("Barbell Bench Press")),
                    .init("mon-a2", "A2. Barbell Bent-Over Row", ["4×6-8", "3-1-1-0", "90s"],
                          "Primary horizontal pull, right beside the rack. Load a second bar on the floor for it if one's free: stripping plates between bench and row every round kills the superset. Balances pressing volume, builds thick lats and mid-back. Rest 90s after the pair, then back to A1.",
                          logAs: .name("Barbell Bent-Over Row"))
                ]),
                GroupBlock(label: "Superset B · No rest B1→B2 · 60s after pair · One bench", exercises: [
                    .init("mon-b1", "B1. Incline DB Press (30°)", ["3×8-10", "3-0-1-1", "→ B2"],
                          "Upper chest emphasis. Shifts load to clavicular head. Straight to B2 on the same bench, no rest.",
                          logAs: .name("Incline DB Press")),
                    .init("mon-b2", "B2. Chest-Supported DB Row", ["3×8-10", "3-1-1-0", "60s"],
                          "Chest down on the same incline bench. Isolates lats/rhomboids without low-back fatigue. Rest 60s after the pair; RPE 7-8 volume work tolerates the density.",
                          logAs: .name("Chest-Supported DB Row"))
                ]),
                GroupBlock(label: "Giant Set C · C1→C2→C3 no rest · 60s after round · 3 rounds · Cable", exercises: [
                    .init("mon-c1", "C1. Cable Fly (low-to-high)", ["3×12-15", "2-1-2-0", "→ C2"],
                          "Inner/upper chest isolation with constant cable tension. Straight to C2, no rest.",
                          logAs: .name("Cable Fly")),
                    .init("mon-c2", "C2. Half-Kneeling Cable Chop", ["3×10/side", "3-0-1-0", "→ C3"],
                          "Replaces straight-arm pulldown, which trained the lats in their shortest range on a day already carrying two heavy rows, stiffness that caps thoracic rotation. Hips square and still, chop high-to-low across the body, 3s controlled return. Rotation under load for the golf swing. Same cable, straight to C3, no rest. Golf: kneeling locks the hips, so this trains the chest turning over a still pelvis. Eyes stay on a spot on the floor, like the ball.",
                          logAs: .name("Half-Kneeling Cable Chop")),
                    .init("mon-c3", "C3. Face Pulls", ["3×15-20", "2-1-2-0", "60s"],
                          "Rear delt and external rotator health. Non-negotiable prehab. Closes the round; all three moves live on one cable, so heart rate stays up with zero travel. 60s, back to C1.",
                          logAs: .name("Face Pulls"))
                ])
            ]),
            .cardioFinisher(
                title: "⬇ Cardio Finisher · On the Way Out · Pick One ⬇",
                options: [
                    .init("mon-cd1", "Treadmill Run", ["10-12 min", "8:30-9:30/mi", "Zone 2"]),
                    .init("mon-cd2", "Assault Bike", ["10-12 min", "55-65 RPM", "Zone 2"]),
                    .init("mon-cd3", "Stairmaster", ["10-12 min", "Lvl 6-8", "Zone 2"]),
                    .init("mon-cd4", "Incline Walk", ["10-12 min", "12-15%, 3.5 mph", "Zone 2"])
                ],
                note: "Upper body day, so the legs are fresh. Add 4×30s pushes to Zone 3-4 with easy pace between. Running late for work? Skip it: Wednesday and Saturday carry the cardio."
            ),
            .stretchLink
        ]
    )
}
