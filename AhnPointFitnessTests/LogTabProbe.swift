import Foundation
@testable import AhnPointFitness

/// What the Log tab offers, read the way the views read it. The golden test
/// (`LogTabGoldenTests`) calls only this, so the test file itself never has
/// to change when the code behind the Log tab is reorganised.
enum LogTabProbe {
    /// LogView, EditLogView, DemoSeeder and LogHistoryCard: the day's
    /// logged exercises in programme order.
    static func offered(_ day: ProgrammeDay) -> [(String, Int)] {
        Programme.loggable(for: day).map { ($0.name, $0.sets) }
    }

    static var days: [ProgrammeDay] { LogContent.orderedDays }
}
