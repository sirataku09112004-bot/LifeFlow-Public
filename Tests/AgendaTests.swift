import XCTest
@testable import LifeFlowCore

final class AgendaTests: XCTestCase {
    let clock = FlowClock(timeZone: TimeZone(identifier: "Asia/Tokyo")!)
    func testLeapFebruaryAndMondayStart() {
        let feb = clock.calendar.date(from: DateComponents(year: 2024, month: 2, day: 15))!
        let grid = FlowAgenda.grid(feb, calendar: clock.calendar)
        XCTAssertEqual(grid.count,32)
        XCTAssertEqual(grid.compactMap { $0 }.count,29)
        XCTAssertEqual(clock.calendar.component(.weekday, from: grid[3]!),5)
    }
    func testEarlyPlanAndCutoff() {
        let day = clock.calendar.date(from: DateComponents(year: 2026, month: 12, day: 28))!
        let next = day.addingTimeInterval(86400)
        let a = FlowTask(title: "A",day: next,plannedDay: day)
        let b = FlowTask(title: "B",day: day,plannedDay: day)
        let data = FlowData(tasks: [a,b])
        let before = FlowAgenda(data: data,now: next.addingTimeInterval(14399),clock: clock)
        XCTAssertEqual(before.days[day]?.count,2)
        XCTAssertEqual(before.days[next]?.count,1)
        let after = FlowAgenda(data: data,now: next.addingTimeInterval(14400),clock: clock)
        XCTAssertEqual(after.days[day]?.count,1)
        XCTAssertEqual(after.days[next]?.count,1)
    }
}
