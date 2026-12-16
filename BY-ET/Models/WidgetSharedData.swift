import Foundation

let widgetAppGroupID = "group.com.byet.BY-ET"

struct WidgetHabitInfo: Codable {
    var text: String
    var iconName: String
    var isCompleted: Bool
}

struct WidgetData {
    var catImageName: String = "type4_묵묵하게"
    var todayCompletedCount: Int = 0
    var habits: [WidgetHabitInfo] = []
    var anyFlipped: Bool = false

    // --- 위젯에서 읽기 ---
    static func load() -> WidgetData {
        guard let defaults = UserDefaults(suiteName: widgetAppGroupID) else {
            return WidgetData()
        }

        let todayID = currentTodayID()
        let isToday = (defaults.string(forKey: "widgetTodayID") ?? "") == todayID

        var habits: [WidgetHabitInfo] = []
        if isToday,
           let data = defaults.data(forKey: "widgetHabits"),
           let decoded = try? JSONDecoder().decode([WidgetHabitInfo].self, from: data) {
            habits = decoded
        }

        return WidgetData(
            catImageName: defaults.string(forKey: "catImageName") ?? "type4_묵묵하게",
            todayCompletedCount: isToday ? defaults.integer(forKey: "widgetTodayCompletedCount") : 0,
            habits: habits,
            anyFlipped: isToday ? defaults.bool(forKey: "widgetAnyFlipped") : false
        )
    }

    // --- 메인 앱에서 쓰기 ---
    static func syncFromApp(catImageName: String, habits: [WidgetHabitInfo], anyFlipped: Bool) {
        guard let shared = UserDefaults(suiteName: widgetAppGroupID) else { return }

        shared.set(catImageName, forKey: "catImageName")
        shared.set(currentTodayID(), forKey: "widgetTodayID")
        shared.set(habits.filter(\.isCompleted).count, forKey: "widgetTodayCompletedCount")
        shared.set(anyFlipped, forKey: "widgetAnyFlipped")

        if let data = try? JSONEncoder().encode(habits) {
            shared.set(data, forKey: "widgetHabits")
        }
    }

    static func currentTodayID(for date: Date = Date()) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    static func currentDateString(for date: Date = Date()) -> String {
        let cal = Calendar.current
        return "\(cal.component(.month, from: date))월 \(cal.component(.day, from: date))일"
    }
}
