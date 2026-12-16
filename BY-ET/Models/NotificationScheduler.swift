import Foundation
import UserNotifications

// 하루 최대 3개 알림 (오전 8시 고정 1개 + 카드 알림 최대 2개)
//
// 카드 알림 묶음 규칙:
//   - 오전 8시 ±2h 이내 → 아침 알림에 흡수 (별도 미등록)
//   - 나머지 중 2h 이내로 가까운 쌍 → 더 이른 시각에 묶음
//   - 3개가 남으면 첫 번째 단독 + 나머지 2개 묶음
//
// 아침 8시 알림: 날마다 번갈아 사용하기 위해 반복 트리거 대신 7일치 미리 등록
enum NotificationScheduler {
    private static let identifierPrefix = "habit"
    private static let dailyReminderPrefix = "dailyCardReminder"
    private static let mergeWindow: TimeInterval = 2 * 60 * 60
    private static let morningHour = 8

    // 습관 코드와 끼니 슬롯 이름을 함께 전달하기 위한 내부 타입
    private struct HabitEntry {
        let record: HabitRecord
        let mealSlotName: String?   // nil이면 끼니 무관 알림
    }

    // MARK: - 알림 문구 (시점별 2종, 날마다 번갈아 사용)
    // 짝수일 → 인덱스 0, 홀수일 → 인덱스 1

    private static let morningCopy: [(title: String, body: String)] = [
        ("오늘의 습관카드가 도착했어요",
         "고양이가 오늘 카드를 골라뒀어요. 열어볼까요?"),
        ("좋은 아침이에요 ☀️",
         "오늘은 딱 하나만 해봐요. 오늘의 카드 확인하기")
    ]

    private static let mealCopy: [(title: String, body: String)] = [
        ("곧 {끼니} 시간이에요 🍚",
         "먹기 전에 하나만: {습관}"),
        ("{끼니} 먹기 전 잠깐!",
         "{습관}, 기억하고 계시죠?")
    ]

    private static let outingCopy: [(title: String, body: String)] = [
        ("나가기 전 체크 👟",
         "오늘은 {습관}, 나가는 길에 해봐요"),
        ("외출 준비 중이세요?",
         "문 나서기 전에 {습관} 한 번!")
    ]

    private static let arrivalCopy: [(title: String, body: String)] = [
        ("곧 집이죠? 🏠",
         "들어가자마자 {습관}부터 해볼까요?"),
        ("오늘도 수고했어요",
         "집 가는 길에 {습관} 떠올려봐요")
    ]

    private static let fixedDailyCopy: [(title: String, body: String)] = [
        ("오후 2시, 나른할 시간 ☕",
         "지금 {습관} 하나면 오후가 달라져요"),
        ("하루 절반 지났어요",
         "{습관} 아직이라면 지금이 딱 좋아요")
    ]

    private static let eveningCopy: [(title: String, body: String)] = [
        ("오늘 하루 어땠어요? 🌙",
         "{습관} 했다면 체크하고 고양이 HP 채워줘요"),
        ("자기 전에 잠깐",
         "습관 체크 잊지 않으셨죠?")
    ]

    // MARK: - 헬퍼

    // 날짜 홀짝 기반 변형 인덱스 (0 or 1)
    private static func variantIndex(for date: Date) -> Int {
        (Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0) % 2
    }

    // {습관}, {끼니} 플레이스홀더 치환
    private static func fill(_ template: String, habit: String = "", meal: String = "") -> String {
        template
            .replacingOccurrences(of: "{습관}", with: habit)
            .replacingOccurrences(of: "{끼니}", with: meal)
    }

    // 아침 알림 개별 취소용 날짜 문자열 (yyyy-MM-dd)
    private static func dateKey(for date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(String(format: "%02d", c.month ?? 0))-\(String(format: "%02d", c.day ?? 0))"
    }

    // MARK: - 권한 요청

    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    // MARK: - 아침 8시 알림 (7일치 미리 등록 → 날마다 문구 번갈아 사용)

    static func scheduleDailyReminder() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let pendingIDs = Set(pending.map(\.identifier))
            let calendar = Calendar.current
            let now = Date.now

            for dayOffset in 0..<7 {
                guard let futureDate = calendar.date(byAdding: .day, value: dayOffset, to: now),
                      let eightAM = calendar.date(bySettingHour: morningHour, minute: 0, second: 0, of: futureDate),
                      eightAM > now else { continue }

                let id = "\(dailyReminderPrefix)_\(dateKey(for: futureDate))"
                guard !pendingIDs.contains(id) else { continue }

                let variant = variantIndex(for: futureDate)
                let (title, body) = morningCopy[variant]
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = body
                content.sound = .default
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: eightAM)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }
        }
    }

    // 오늘 카드 3개를 모두 오픈했을 때 오늘 아침 알림 취소
    static func cancelDailyReminder() {
        let id = "\(dailyReminderPrefix)_\(dateKey(for: Date.now))"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    // MARK: - 카드 알림 등록 (최대 2개)
    // - 각 습관별 가장 이른 미래 알림 시각 1개
    // - 오전 8시 ±2h 이내 → 아침 알림에 흡수
    // - 2h 이내 쌍 → 이른 시각에 묶음, 3개 남으면 첫 단독 + 나머지 2개 묶음

    static func scheduleToday(codes: [String], completedCodes: Set<String> = [], on date: Date = .now) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let habitIDs = pending.map(\.identifier).filter { $0.hasPrefix(identifierPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: habitIDs)

            let profile = HabitStore.profile ?? .fallback()
            let now = Date.now
            let calendar = Calendar.current

            guard let eightAM = calendar.date(bySettingHour: morningHour, minute: 0, second: 0, of: date) else { return }

            // 완료되지 않은 습관별 첫 번째 미래 알림 시각 + 끼니 슬롯 이름
            var entries: [(entry: HabitEntry, date: Date)] = []
            for code in codes where !completedCodes.contains(code) {
                guard let habit = HabitDatabase.habit(code: code) else { continue }

                if case .meal(let slots) = habit.notification {
                    for slot in slots {
                        guard let meal = profile.meals.first(where: { $0.name == slot.rawValue && !$0.isSkipped }),
                              let base = calendar.date(bySettingHour: meal.hour, minute: meal.minute, second: 0, of: date),
                              let fireDate = calendar.date(byAdding: .minute, value: HabitEngine.reminderLeadMinutes, to: base),
                              fireDate > now else { continue }
                        entries.append((HabitEntry(record: habit, mealSlotName: slot.rawValue), fireDate))
                        break
                    }
                } else {
                    let dates = HabitEngine.notificationDates(for: habit, profile: profile, on: date)
                    if let fireDate = dates.first(where: { $0 > now }) {
                        entries.append((HabitEntry(record: habit, mealSlotName: nil), fireDate))
                    }
                }
            }
            entries.sort { $0.date < $1.date }

            // 8am ±2h 이내는 아침 알림에 흡수
            let cardEntries = entries.filter { abs($0.date.timeIntervalSince(eightAM)) >= mergeWindow }

            // 연속 그루핑: 앞 항목과 2h 이내면 같은 그룹
            var groups: [(habits: [HabitEntry], date: Date)] = []
            for item in cardEntries {
                if var last = groups.last, item.date.timeIntervalSince(last.date) < mergeWindow {
                    last.habits.append(item.entry)
                    groups[groups.count - 1] = last
                } else {
                    groups.append(([item.entry], item.date))
                }
            }

            // 3그룹이면 2번째와 3번째를 2번째 시각에 묶음
            if groups.count == 3 {
                let combined = groups[1].habits + groups[2].habits
                groups = [groups[0], (combined, groups[1].date)]
            }

            for (index, group) in groups.prefix(2).enumerated() {
                center.add(makeRequest(for: group.habits, fireDate: group.date, index: index))
            }
        }
    }

    // 습관 완료 시 해당 코드가 포함된 카드 알림 취소
    static func cancelNotifications(code: String) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let toCancel = pending
                .filter { req in
                    guard req.identifier.hasPrefix(identifierPrefix) else { return false }
                    let parts = req.identifier.split(separator: "|")
                    guard parts.count >= 2 else { return false }
                    return parts[1].split(separator: "+").map(String.init).contains(code)
                }
                .map(\.identifier)
            center.removePendingNotificationRequests(withIdentifiers: toCancel)
        }
    }

    // MARK: - 알림 요청 생성

    private static func notificationID(habits: [HabitEntry], index: Int) -> String {
        "\(identifierPrefix)|\(habits.map(\.record.code).joined(separator: "+"))|\(index)"
    }

    private static func makeRequest(for habits: [HabitEntry], fireDate: Date, index: Int) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()

        if habits.count == 1 {
            let entry = habits[0]
            let variant = variantIndex(for: fireDate)
            let (tmplTitle, tmplBody): (String, String)
            switch entry.record.notification {
            case .meal:       (tmplTitle, tmplBody) = mealCopy[variant]
            case .beforeOuting:  (tmplTitle, tmplBody) = outingCopy[variant]
            case .beforeArrival: (tmplTitle, tmplBody) = arrivalCopy[variant]
            case .fixedDaily:    (tmplTitle, tmplBody) = fixedDailyCopy[variant]
            case .evening:       (tmplTitle, tmplBody) = eveningCopy[variant]
            }
            content.title = fill(tmplTitle, habit: entry.record.text, meal: entry.mealSlotName ?? "")
            content.body  = fill(tmplBody,  habit: entry.record.text, meal: entry.mealSlotName ?? "")
        } else {
            content.title = "오늘의 습관"
            content.body  = "오늘의 습관 \(habits.count)개: \(habits.map(\.record.text).joined(separator: ", "))"
        }

        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        return UNNotificationRequest(identifier: notificationID(habits: habits, index: index),
                                     content: content,
                                     trigger: trigger)
    }
}
