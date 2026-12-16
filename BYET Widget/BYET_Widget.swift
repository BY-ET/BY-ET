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
        d.catImageName = "label=4, type=Default"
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
        }
        .configurationDisplayName("BY-ET 오늘의 습관")
        .description("오늘의 습관 달성 현황을 확인하세요.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Entry View (family selector)

struct BYETWidgetEntryView: View {
    let entry: BYETEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [Color("P200"), Color("P300")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .widgetURL(URL(string: "byET://rutine"))
        default:
            MediumWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [Color("P200"), Color("P300")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .widgetURL(URL(string: "byET://rutine"))
        }
    }
}

// MARK: - 작은 위젯 (고양이 + 오늘의 습관 + X/3 달성)

struct SmallWidgetView: View {
    let entry: BYETEntry

    var body: some View {
        VStack(spacing: 0) {
            Image(entry.data.catImageName)
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)

            Text("오늘의 습관")
                .font(.F_footnotemedium)
                .foregroundColor(Color("P500"))

            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text("\(entry.data.todayCompletedCount)")
                    .font(.F_Display)
                    .foregroundColor(Color("P500"))
                Text("/3 달성")
                    .font(.F_Bodymedium)
                    .foregroundColor(Color("P500"))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 중간 위젯 (고양이 | 날짜 + X/3 달성 + 습관 목록)

struct MediumWidgetView: View {
    let entry: BYETEntry

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(spacing: 0){
                Image(entry.data.catImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                
                Text(WidgetData.currentDateString())
                    .font(.F_footnotemedium)
                    .foregroundColor(Color("P500"))
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("\(entry.data.todayCompletedCount)")
                        .font(.F_Display)
                        .foregroundColor(Color("P500"))
                    Text("/3 달성")
                        .font(.F_Bodymedium)
                        .foregroundColor(Color("P500"))
                }
            }
        
            // 오른쪽: 습관 목록
            VStack(spacing: 4) {
                if !entry.data.anyFlipped {
                    Text("앱을 열어 오늘의 습관을\n확인하세요")
                        .font(.F_footnotemedium)
                        .foregroundColor(Color("P500"))
                        .lineLimit(2)
                } else {
                    ForEach(Array(entry.data.habits.enumerated()), id: \.offset) { _, habit in
                        HabitRowView(habit: habit)
                    }
                }
            }
        }
    }
}

// MARK: - 습관 행 (흰색 카드 + 아이콘 + 텍스트)

struct HabitRowView: View {
    let habit: WidgetHabitInfo

    var body: some View {
        HStack(spacing: 8) {
            Image(habit.iconName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundColor(habit.isCompleted ? Color("P400") : Color("G200"))

            Text(habit.text)
                .font(.F_footnotemedium)
                .foregroundColor(habit.isCompleted ? Color("G200") : Color("P500"))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 8)
        .frame(width: 216, height: 40)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("P050"))
        )
    }
}

// MARK: - 미리보기

#Preview("Small", as: .systemSmall) {
    BYETWidget()
} timeline: {
    BYETEntry(date: .now, data: {
        var d = WidgetData()
        d.catImageName = "label=4, type=Default"
        d.todayCompletedCount = 0
        return d
    }())
}

#Preview("Medium", as: .systemMedium) {
    BYETWidget()
} timeline: {
    BYETEntry(date: .now, data: {
        var d = WidgetData()
        d.catImageName = "label=4, type=Default"
        d.todayCompletedCount = 1
        d.habits = [
            WidgetHabitInfo(text: "장을 볼 때 채소 코너에서만 10분 이상 살펴보기", iconName: "ic_운동", isCompleted: true),
            WidgetHabitInfo(text: "식사 30분 전, 물 500ml를 마신다", iconName: "ic_식단", isCompleted: false),
            WidgetHabitInfo(text: "3층 이하는 무조건 엘리베이터 대신 계단을 이용한다", iconName: "ic_환경", isCompleted: false)
        ]
        return d
    }())
}
