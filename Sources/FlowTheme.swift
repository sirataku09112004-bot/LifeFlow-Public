import SwiftUI
import UIKit

enum FlowTheme {
    private static func pair(_ light: Int, _ dark: Int) -> Color {
        Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((rgb >> 16) & 255)/255,
                           green: CGFloat((rgb >> 8) & 255)/255,
                           blue: CGFloat(rgb & 255)/255, alpha: 1)
        })
    }
    static let background = pair(0xF2F6F7, 0x101719)
    static let card = pair(0xFFFFFF, 0x1B2529)
    static let pale = pair(0xD9EFEE, 0x234348)
    static let accent = pair(0x057474, 0x087D7B)
    static let ink = pair(0x172E38, 0xEFF6F7)
    static let action = pair(0x006565, 0x77DDD4)
    static let star = pair(0x8E5D00, 0xFFD381)
}

extension View {
    func flowScreen() -> some View {
        scrollContentBackground(.hidden)
            .background(FlowTheme.background)
            .foregroundStyle(FlowTheme.ink)
    }
}

struct FlowHelp: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("今日と予定") {
                    Text("上位3件は並び替えた順に未完了だけを表示します。すべてに戻すと完了の取り消しと今後の予定も確認できます。")
                    Text("カレンダーの点は予定・年間目標・記録です。日付を選び＋で追加できます。繰り返しは登録済みの回だけを表示します。")
                    Text("習慣タブでは月曜始まりの1週間を表示します。項目を開くと休養の記録や過去の訂正ができます。")
                }
                Section("ToDo") {
                    Text("＋からタスクを追加。日付を文章に書くと、予定日に反映します。例「明日買い物」「11月15日レポート提出」。")
                    Text("✓で達成、×で失敗を記録します。通常のToDoは×で翌営業日（月〜金、祝日は未判定）へ移ります。日は午前4時に切り替わります。")
                    Text("タスク名をタップすると編集できます。★でお気に入り、歯車で通知・履歴・バックアップを開けます。")
                }
                Section("年間目標・習慣") {
                    Text("年間目標のサブタスクは今日のToDoへ追加できます。目標のチェックは年間目標から操作します。")
                    Text("習慣はToDoで✓・×を記録します。習慣の詳細で日別の記録や週の目標を確認でき、休養日も記録できます。")
                }
            }
            .flowScreen()
            .navigationTitle("使い方")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("閉じる") { dismiss() } } }
        }
    }
}

struct FlowMeter: View {
    @Environment(\.accessibilityReduceMotion) private var reduced
    let fraction: Double
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(FlowTheme.pale)
                Capsule().fill(FlowTheme.accent)
                    .frame(width: max(0,proxy.size.width * fraction))
            }
        }.frame(height: 7)
         .animation(reduced ? nil : .easeOut(duration: 0.22), value: fraction)
    }
}
