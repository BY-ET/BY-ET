import WidgetKit
import SwiftUI

// MARK: - Entry & Provider

struct BYETEntry: TimelineEntry {
    let date: Date
    let data: WidgetData
}

struct BYETProvider: TimelineProvider {
    func placeholder(in context: Context) -> BYETEntry {
        BYETEntry(date: Date(), data: sampleData())
    }

    func getSnapshot(in context: Context, completion: @escaping (BYETEntry) -> Void) {
        completion(BYETEntry(date: Date(), data: WidgetData.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BYETEntry>) -> Void) {
        let entry = BYETEntry(date: Date(), data: WidgetData.load())
        // 자정에 리프레시 (날짜·습관 갱신)
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        )
        completion(Timeline(entries: [entry], policy: .after(midnight)))
    }

    private func sampleData() -> WidgetData {
        var d = WidgetData()
        d.catImageName = "type4_묵묵하게"
        d.todayCompletedCount = 1
        d.habits = [
            WidgetHabitInfo(text: "장을 볼 때 채소 코너에서만 10분 이상 살펴보기", iconName: "ic_운동", isCompleted: true),
            WidgetHabitInfo(text: "식사 30분 전, 물 500ml를 마신다", iconName: "ic_식단", isCompleted: false),
            WidgetHabitInfo(text: "3층 이하는 무조건 엘리베이터 대신 계단을 이용한다", iconName: "ic_환경", isCompleted: false)
        ]
        return d
    }
}

// MARK: - Widget Configuration

struct BYETWidget: Widget {
    let kind = "BYETWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BYETProvider()) { entry in
            BYETWidgetEntryView(entry: entry)
                .containerBackground(Color("P400"), for: .widget)
        }
        .configurationDisplayName("BY-ET 오늘의 습관")
        .description("오늘의 습관 달성 현황을 확인하세요.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Entry View

struct BYETWidgetEntryView: View {
    let entry: BYETEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}

// MARK: - 작은 위젯 (고양이 + 오늘의 습관 + X/3 달성)

struct SmallWidgetView: View {
    let entry: BYETEntry

    var body: some View {
        VStack(spacing: 2) {
            Image(entry.data.catImageName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text("오늘의 습관")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.85))

            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text("\(entry.data.todayCompletedCount)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("/3 달성")
                    .font(.subheadline.bold())
                    .foregroundColor(.white.opacity(0.85))
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }
}

// MARK: - 중간 위젯 (고양이 | 날짜 + X/3 달성 + 습관 3개)

struct MediumWidgetView: View {
    let entry: BYETEntry

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            // 왼쪽: 고양이 이미지
            Image(entry.data.catImageName)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: .infinity)
                .padding(.vertical, 4)

            // 오른쪽: 정보
            VStack(alignment: .leading, spacing: 4) {
                Text(WidgetData.currentDateString())
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.75))

                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("\(entry.data.todayCompletedCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("/3 달성")
                        .font(.subheadline.bold())
                        .foregroundColor(.white.opacity(0.85))
                }

                Spacer(minLength: 4)

                if entry.data.habits.isEmpty {
                    Text("앱을 열어 오늘의 습관을\n확인하세요")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.75))
                        .lineLimit(2)
                } else {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(Array(entry.data.habits.enumerated()), id: \.offset) { _, habit in
                            HabitRowView(habit: habit)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
    }
}

// MARK: - 습관 행 (아이콘 + 텍스트)

struct HabitRowView: View {
    let habit: WidgetHabitInfo

    var body: some View {
        HStack(spacing: 5) {
            Image(habit.iconName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 13, height: 13)
                .foregroundColor(.white.opacity(habit.isCompleted ? 0.4 : 0.9))

            Text(habit.text)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(habit.isCompleted ? 0.4 : 0.9))
                .lineLimit(1)
                .strikethrough(habit.isCompleted, color: .white.opacity(0.4))
        }
    }
}

// MARK: - 미리보기

#Preview("Small", as: .systemSmall) {
    BYETWidget()
} timeline: {
    var d = WidgetData()
    d.catImageName = "type4_묵묵하게"
    d.todayCompletedCount = 0
    d.habits = []
    return BYETEntry(date: .now, data: d)
}

#Preview("Medium", as: .systemMedium) {
    BYETWidget()
} timeline: {
    var d = WidgetData()
    d.catImageName = "type4_묵묵하게"
    d.todayCompletedCount = 1
    d.habits = [
        WidgetHabitInfo(text: "장을 볼 때 채소 코너에서만 10분 이상 살펴보기", iconName: "ic_운동", isCompleted: true),
        WidgetHabitInfo(text: "식사 30분 전, 물 500ml를 마신다", iconName: "ic_식단", isCompleted: false),
        WidgetHabitInfo(text: "3층 이하는 무조건 엘리베이터 대신 계단을 이용한다", iconName: "ic_환경", isCompleted: false)
    ]
    return BYETEntry(date: .now, data: d)
}
