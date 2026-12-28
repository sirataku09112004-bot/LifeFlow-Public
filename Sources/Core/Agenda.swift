import Foundation

/// Only real occurrences, never projected repeats. History uses the 04:00 boundary.
struct FlowAgenda {
    struct Day {
        var tasks: [FlowTask] = []
        var goals: [FlowGoal] = []
        var events: [FlowEvent] = []
        var count: Int { tasks.count + goals.count + events.count }
    }
    var days: [Date: Day] = [:]
    init(data: FlowData, now: Date, clock: FlowClock) {
        let today = clock.today(now)
        for task in data.tasks {
            var dates: Set<Date> = [clock.day(task.day),clock.day(task.deadline)]
            if task.isPlannedToday(today, clock: clock) { dates.insert(today) }
            for day in dates { days[day, default: Day()].tasks.append(task) }
        }
        for goal in data.annualGoals {
            days[clock.day(goal.deadline), default: Day()].goals.append(goal)
        }
        for event in data.history where event.outcome == .completed || event.outcome == .failed {
            days[clock.today(event.recordedAt), default: Day()].events.append(event)
        }
    }

    static func grid(_ date: Date, calendar c: Calendar) -> [Date?] {
        guard let first = c.dateInterval(of: .month, for: date)?.start,
              let range = c.range(of: .day, in: .month, for: first) else { return [] }
        let offset = (c.component(.weekday, from: first) + 5) % 7
        return Array<Date?>(repeating: nil, count: offset) + range.map {
            c.date(byAdding: .day, value: $0 - 1, to: first)
        }
    }
}
