import SwiftUI

struct FlowAgendaView: View {
    @EnvironmentObject private var store: FlowStore
    @Environment(\.scenePhase) private var phase
    @State private var now = Date()
    @State private var selection: Date?
    @State private var editing: FlowTask?
    private var cal: Calendar { store.clock.calendar }
    private var today: Date { store.clock.today(now) }
    private var date: Date { selection ?? today }
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    private func move(_ offset: Int) {
        guard let first = cal.dateInterval(of: .month, for: date)?.start else { return }
        selection = cal.date(byAdding: .month, value: offset, to: first)
    }
    var body: some View {
        let agenda = FlowAgenda(data: store.data, now: now, clock: store.clock)
        let day = agenda.days[date] ?? FlowAgenda.Day()
        return NavigationStack {
            List {
                Section {
                    month(agenda).listRowInsets(EdgeInsets(top: 8, leading: 6, bottom: 10, trailing: 6))
                }.listRowBackground(FlowTheme.card)
                Section(store.clock.label(date)) {
                    if day.count == 0 {
                        Text("予定も記録もありません").foregroundStyle(.secondary)
                    }
                    ForEach(day.tasks) { task in
                        Button { editing = task } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(task.title).font(.headline).foregroundStyle(FlowTheme.ink)
                                Text(detail(task)).font(.caption).foregroundStyle(FlowTheme.action)
                            }
                        }
                    }
                    ForEach(day.goals) { goal in
                        NavigationLink { FlowGoalDetail(goalID: goal.id) } label: {
                            Label(goal.title, systemImage: "target")
                            Spacer()
                            Text(goal.isDone ? "達成" : "目標期限").font(.caption)
                        }
                    }
                    ForEach(day.events) { event in
                        Label(event.title, systemImage: event.outcome == .completed ? "checkmark.circle.fill" : "xmark.circle")
                            .foregroundStyle(.secondary)
                            .accessibilityLabel(event.title + (event.outcome == .completed ? "、達成" : "、未達成"))
                    }
                }.listRowBackground(FlowTheme.card)
            }
            .flowScreen()
            .navigationTitle("カレンダー").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("今日") { selection = nil } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { editing = FlowTask(title: "", day: date) } label: {
                        Image(systemName: "plus").accessibilityLabel("選択日に追加")
                    }.disabled(!store.ready)
                }
            }
            .sheet(item: $editing) { task in TaskEditor(task: task) }
            .onAppear { now = Date() }
            .onReceive(timer) { now = $0 }
            .onChange(of: phase) { if $0 == .active { now = Date() } }
        }
    }
    private func detail(_ task: FlowTask) -> String {
        if task.habitGoal != nil { return "習慣" }
        if date == store.clock.day(task.deadline) { return "締切" }
        return (date == store.clock.day(task.day) ? "繰り越し" : "今日やる") + " ・ 締切 " + store.clock.label(task.deadline)
    }
    private func month(_ agenda: FlowAgenda) -> some View {
        let days = FlowAgenda.grid(date, calendar: cal)
        return VStack(spacing: 4) {
            HStack {
                Button { move(-1) } label: {
                    Image(systemName: "chevron.left").frame(width: 44,height: 44)
                }.accessibilityLabel("前の月")
                Spacer()
                Text(String(cal.component(.year, from: date)) + "年" + String(cal.component(.month, from: date)) + "月")
                    .font(.headline).monospacedDigit()
                Spacer()
                Button { move(1) } label: {
                    Image(systemName: "chevron.right").frame(width: 44,height: 44)
                }.accessibilityLabel("次の月")
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(),spacing: 0),count: 7),spacing: 0) {
                ForEach(["月","火","水","木","金","土","日"],id: \.self) { s in
                    Text(s).font(.caption).foregroundStyle(.secondary)
                }
                ForEach(days.indices, id: \.self) { i in
                    if let d = days[i] { cell(d, agenda.days[d] ?? FlowAgenda.Day()) }
                    else { Color.clear.frame(height: 44) }
                }
            }
            HStack(spacing: 14) {
                key("予定",FlowTheme.accent)
                key("目標",FlowTheme.star)
                key("記録",.secondary)
            }.font(.caption)
        }.buttonStyle(.borderless)
    }
    private func key(_ label: String,_ color: Color) -> some View {
        HStack(spacing: 4) { Circle().fill(color).frame(width: 6,height: 6); Text(label) }
    }
    private func cell(_ d: Date,_ entry: FlowAgenda.Day) -> some View {
        let active = date == d
        return Button { selection = d } label: {
            VStack(spacing: 3) {
                Text(String(cal.component(.day,from: d))).monospacedDigit()
                    .font(.body.weight(d == today || active ? .bold : .regular))
                    .foregroundStyle(active ? Color.white : FlowTheme.ink)
                HStack(spacing: 3) {
                    if !entry.tasks.isEmpty { Circle().fill(active ? Color.white : FlowTheme.accent).frame(width: 5) }
                    if !entry.goals.isEmpty { Circle().fill(active ? Color.yellow : FlowTheme.star).frame(width: 5) }
                    if !entry.events.isEmpty { Circle().fill(active ? Color.white.opacity(0.7) : Color.secondary).frame(width: 5) }
                }.frame(height: 5)
            }
            .frame(maxWidth: .infinity,minHeight: 44)
            .background(Circle().fill(active ? FlowTheme.accent : d == today ? FlowTheme.pale : Color.clear).padding(2))
            .contentShape(Rectangle())
        }.accessibilityLabel(store.clock.label(d) + "、" + String(entry.count) + "件")
         .accessibilityAddTraits(active ? .isSelected : [])
    }
}
