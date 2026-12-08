import Foundation

extension Programme {
    static let thursday = DayContent(
        day: .thu,
        title: "Thu · Arms + Shoulders",
        subtitle: "~75 min · Turf → Back Room → Cardio",
        tag: .abs,
        sections: [
            .mobilityPrimer(
                dividerTitle: "⬇ Mobility Primer · 5 min ⬇",
                label: "Warm-Up · Opens the T-Spine, Then Preps Shoulders for Pressing",
                items: [
                    .init("thu-mp1", "Peanut (or gym foam roller) T-Spine Extension · 4 positions × 5 reps (open the upper back BEFORE pressing overhead)"),
                    .init("thu-mp2", "Heel-Sit Reach-Back · 6/side, 3s hold (t-spine rotation, hips locked on heels)"),
                    .init("thu-mp4", "Wall Slide (shoulder W to Y) · 2×10"),
                    .init("thu-mp5", "Band Dislocate (wide → narrow grip) · 2×10"),
                    .init("thu-mp7", "Band External Rotation · 2×12/side")
                ]
            ),
            .groups([
                GroupBlock(label: "Power Primer · 5 min · Turf", labelColor: .orange, exercises: [
                    .init("thu-p1", "P1. Battle Rope Alternating Waves", ["3×15s", "Max effort", "30s"],
                          "Fast, small, alternating waves from the shoulders, hips low. Warms the delts and elbows under speed before the overhead press and gets heart rate up in 45 seconds of total work.",
                          logAs: .notLogged),
                    .init("thu-p2", "P2. Half-Kneel Battle Rope Slam", ["3×6/side", "Max effort", "30s"],
                          "Half-kneeling removes the legs, so the slam comes from the trunk and lats. Overhead reach, then drive both ropes down hard. Switch knees each set.",
                          logAs: .notLogged)
                ]),
                GroupBlock(label: "Superset A · No rest A1→A2 · 90s after pair · One bench", exercises: [
                    .init("thu-a1", "A1. Seated DB OHP", ["4×6-8", "3-0-1-0", "→ A2"],
                          "Primary shoulder compound. Seated removes leg drive. Straight to A2 with no rest; press and curl don't compete.",
                          logAs: .name("Seated DB OHP")),
                    .init("thu-a2", "A2. EZ-Bar Curl", ["3×6-8", "3-0-1-1", "90s"],
                          "Primary bicep mass builder. EZ-bar reduces wrist strain. Bring a fixed EZ bar from the rack to your bench before the first set. Rest 90s after the pair.",
                          logAs: .name("EZ-Bar Curl"))
                ]),
                GroupBlock(label: "Superset B · No rest B1→B2 · 45s after pair · Cable", exercises: [
                    .init("thu-b1", "B1. Cable Lateral Raise", ["3×12-15", "2-1-2-0", "→ B2"],
                          "Medial delt width. Cables maintain constant tension. Straight to B2 on the same cable, no rest.",
                          logAs: .name("Cable Lateral Raise")),
                    .init("thu-b2", "B2. OH Tricep Extension", ["3×10-12", "2-1-2-0", "45s"],
                          "Rope on the same cable, facing away. Long head of triceps in the stretched position. Rest 45s after the pair.",
                          logAs: .name("OH Tricep Extension"))
                ]),
                GroupBlock(label: "Superset C · No rest C1→C2 · 45s after pair · Pec fly / rear delt machine", exercises: [
                    .init("thu-c1", "C1. Reverse Pec Deck", ["3×12-15", "2-1-2-0", "→ C2"],
                          "Rear delt isolation. Balances heavy pressing. Straight to C2, no rest.",
                          logAs: .name("Reverse Pec Deck")),
                    .init("thu-c2", "C2. Hammer Curl", ["3×10-12", "2-0-1-1", "45s"],
                          "Bring the DBs to the machine and curl standing beside it. Brachialis is fresh here, so load these properly. Rest 45s after the pair.",
                          logAs: .name("Hammer Curl"))
                ]),
                GroupBlock(label: "Superset D · No rest D1→D2 · 45s after pair · One bench", exercises: [
                    .init("thu-d1", "D1. Dip Machine / CG Bench", ["3×8-10", "3-0-1-0", "→ D2"],
                          "Compound tricep movement. Default: close-grip DB press on your bench (DBs touching, elbows tucked), so D2 is one step away. Use the dip setting on the assisted pull-up machine only if it's free and your bench is beside it.",
                          logAs: .name("Dip Machine / CG Bench")),
                    .init("thu-d2", "D2. Incline DB Curl", ["3×10-12", "3-0-1-1", "45s"],
                          "Finisher. Stretch-position exercise that works even when fatigued because the incline does the work. 25–30 lb is plenty here. Rest 45s after the pair.",
                          logAs: .name("Incline DB Curl"))
                ])
            ]),
            .abCircuit(
                title: "⬇ Ab Circuit at the Cable Station ⬇",
                groupLabel: "Ab Circuit · CABLE STATION · 2 Rounds · No rest between",
                items: [
                    .init("thu-e1", "E1. Cable Crunch (kneeling)", ["12-15", "2-1-2-0"],
                          "Kneeling at cable stack, rope attachment high, crunch down pulling elbows to knees. Direct rectus flexion under constant load, the strongest loaded ab exercise available.",
                          logAs: .notLogged),
                    .init("thu-e2", "E2. Cable Woodchop (high-to-low)", ["10/side", "2-0-1-0"],
                          "Rotational power chain. Explosive on the concentric, controlled return. Trains the same kinematic sequence as a golf swing: lead hip pull + trail side rotation. Golf: start it with the hips, not the hands. Lead hip clears, then chest, then arms: the downswing order.",
                          logAs: .notLogged),
                    .init("thu-e3", "E3. Cable Pallof Press (standing)", ["12/side", "2-2-1-0"],
                          "Standing perpendicular to cable, handle at sternum, press straight out and hold 2s. Anti-rotation isometric. Core has to resist the pull, no rep cheating possible. Golf: set up in your address posture, slight hinge. Resisting the pull is the trunk control that holds spine angle through impact; ribs don't turn toward the stack.",
                          logAs: .notLogged),
                    .init("thu-e4", "E4. Cable Reverse Woodchop (low-to-high)", ["10/side", "2-0-1-0"],
                          "Cable low, explode up and across body to opposite shoulder. Opposite direction from E2. Hits the rotational chain from the other angle, critical for balanced oblique development. Golf: push off the trail foot into the lead side and finish tall, belt buckle to the target, like a held finish.",
                          logAs: .notLogged),
                    .init("thu-e5", "E5. Cable Side Bend (standing)", ["12/side", "2-1-1-0"],
                          "Stand sideways to cable, handle at hip height, lean away against resistance. Direct oblique isolation under constant tension.",
                          logAs: .notLogged),
                    .init("thu-e6", "E6. Cable Chop Sprint (alternating)", ["30s", "Max effort"],
                          "Heart-rate spike station, zero steps from the stack. Moderate weight, alternating sides, as many explosive chops as you can in 30s. Pushes the circuit into Zone 3–4 and banks extra rotational power reps for the golf swing. 60s rest → Round 2. Golf: speed with sequence. Hips first even when tired; if the arms start leading, drop the weight.",
                          logAs: .notLogged)
                ]
            ),
            .cardioFinisher(
                title: "⬇ Cardio Finisher · On the Way Out · Pick One ⬇",
                options: [
                    .init("thu-cd1", "Assault Bike Intervals", ["10 min", "30s hard / 30s easy", "Zone 3-4"]),
                    .init("thu-cd2", "Rowing Intervals", ["10 min", "40s hard / 40s easy", "Zone 3-4"]),
                    .init("thu-cd4", "Curved Treadmill Sprints", ["10 min", "20s sprint / 40s walk", "Zone 4"]),
                    .init("thu-cd3", "Incline Treadmill Pushes", ["10 min", "1 min @ 12% brisk / 1 min easy", "Zone 3"])
                ],
                note: "Arms are fried but legs are fresh, so intervals raise heart rate without stealing from Friday. Cap it at 10 min. Running late for work? Skip it."
            ),
            .stretchLink
        ]
    )
}
