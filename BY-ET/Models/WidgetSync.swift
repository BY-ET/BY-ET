import Foundation
import WidgetKit

// 메인 앱에서 위젯 공유 컨테이너에 데이터를 동기화하고 위젯을 리로드합니다.
// habits/completed가 nil이면 고양이 이미지만 갱신합니다.
func syncWidgetData(habits: [Habit]? = nil, completed: [Bool]? = nil, flipped: [Bool]? = nil) {
    let std = UserDefaults.standard
    let catTypeRaw = std.string(forKey: "catTypeRaw") ?? CatType.type4.rawValue
    let catType = CatType(rawValue: catTypeRaw) ?? .type4
    let materialProgress = std.double(forKey: "materialProgress")
    let catImageName = myCatImageName(catType: catType, materialProgress: materialProgress)

    if let habits, let completed {
        let anyFlipped = flipped?.contains(true) ?? false
        let widgetHabits = zip(habits, completed).map { habit, isCompleted in
            WidgetHabitInfo(text: habit.text, iconName: habit.iconName, isCompleted: isCompleted)
        }
        WidgetData.syncFromApp(catImageName: catImageName, habits: widgetHabits, anyFlipped: anyFlipped)
    } else {
        UserDefaults(suiteName: widgetAppGroupID)?.set(catImageName, forKey: "catImageName")
    }

    WidgetCenter.shared.reloadAllTimelines()
}

// MyCatView / ShopView와 동일한 HP 기반 이미지 이름 계산
private func myCatImageName(catType: CatType, materialProgress: Double) -> String {
    let label: Int
    switch catType {
    case .type1: label = 1
    case .type2: label = 2
    case .type3: label = 3
    case .type4: label = 4
    case .type5: label = 5
    case .type6: label = 6
    case .type7: label = 7
    case .type8: label = 8
    }
    let bodyType: String
    if materialProgress < 0.25 {
        bodyType = "Overweight"
    } else if materialProgress < 0.50 {
        bodyType = "Chubby"
    } else if materialProgress < 0.75 {
        bodyType = "Default"
    } else {
        bodyType = "Healthy"
    }
    return "label=\(label), type=\(bodyType)"
}
