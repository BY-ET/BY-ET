import Foundation

// MARK: - 습관 목표 (목표 설정 Q1 선택지와 매핑)

enum TargetGoal: String, Codable, CaseIterable {
    case water = "물 자주 마시기"
    case overeating = "과식하지 않기"
    case alcohol = "술 줄이기"
    case delivery = "외식/배달음식 줄이기"

    // 후보 부족 시 대체할 인접 목표 (앞이 먼저 시도됨)
    var adjacentGoals: [TargetGoal] {
        switch self {
        case .water: return [.overeating]
        case .alcohol: return [.delivery, .overeating]
        case .delivery: return [.overeating]
        case .overeating: return []
        }
    }

    // 목표 설정 화면 선택지 문자열 → 목표 (띄어쓰기 표기 차이 흡수: "외식 / 배달음식 줄이기")
    static func from(option: String) -> TargetGoal {
        let normalized = option.replacingOccurrences(of: " ", with: "")
        return allCases.first { $0.rawValue.replacingOccurrences(of: " ", with: "") == normalized } ?? .overeating
    }
}

// MARK: - 실행 맥락 (유형 테스트 결과가 이 값으로 매핑되어 1차 필터로 작동)

enum HabitContext: String, Codable {
    case any = "무관"
    case dining = "회식·외식형"
    case home = "집·개인공간형"
    case office = "사무실·좌식형"
    case diningDelivery = "회식·외식·배달형"

    // 회식·외식형 ↔ 회식·외식·배달형은 서로 호환되는 맥락으로 취급
    func matches(_ other: HabitContext) -> Bool {
        if self == other { return true }
        let diningGroup: Set<HabitContext> = [.dining, .diningDelivery]
        return diningGroup.contains(self) && diningGroup.contains(other)
    }
}

// MARK: - 알림 트리거 5종 (트리거 기준표 시트)

// 식사 슬롯 (온보딩의 아침/점심/저녁, "먹지 않음" 체크 시 해당 슬롯의 알림·습관 제외)
enum MealSlot: String, CaseIterable {
    case breakfast = "아침"
    case lunch = "점심"
    case dinner = "저녁"
}

enum NotificationRule {
    case meal(slots: [MealSlot])
    case beforeOuting
    case beforeArrival
    case fixedDaily
    case evening
}

// MARK: - 습관 DB 레코드 (습관DB_트리거5종_최종.xlsx 습관DB 시트, 총 82개)

struct HabitRecord {
    let code: String            // D01~(식단), E01~(환경), X01~(운동)
    let category: HabitCategory
    let text: String
    let goal: TargetGoal
    let context: HabitContext
    let difficulty: Int         // 1~3
    let notification: NotificationRule  // 알림 트리거 카테고리 (5종)
    let eventContingent: Bool   // 이벤트(회식·음주 등) 전제 여부. true면 오늘의 습관으로 선택되지 않는다.

    // 카드 이미지 (Assets의 rutine_1 폴더, D03 → "type=D, number=3")
    var imageNumber: Int { Int(code.dropFirst()) ?? 1 }
    var imageName: String { "type=\(code.prefix(1)), number=\(imageNumber)" }

    // "먹지 않음" 처리: 식사 연동 습관은 먹는 끼니가 하나라도 있어야 오늘의 후보가 된다
    // (예: 저녁에만 걸린 습관은 저녁을 건너뛰는 사용자에게 배정되지 않음)
    func isAvailable(meals: [MealTimeSnapshot]) -> Bool {
        guard case .meal(let slots) = notification else { return true }
        return slots.contains { slot in
            meals.contains { $0.name == slot.rawValue && !$0.isSkipped }
        }
    }
}

enum HabitDatabase {
    // 오늘의 습관 선택용 풀: 이벤트 전제(event_contingent=예) 습관은 항상 제외한다.
    static func habits(in category: HabitCategory) -> [HabitRecord] {
        all.filter { $0.category == category && !$0.eventContingent }
    }

    static func habit(code: String) -> HabitRecord? {
        all.first { $0.code == code }
    }

    static let all: [HabitRecord] = [
        // 식단 (D01~D60)
        HabitRecord(code: "D01", category: .eat, text: "식사 30분 전, 물 500ml를 마신다.", goal: .water, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D02", category: .eat, text: "첫 젓가락에 채소나 단백질 반찬을 집는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D03", category: .eat, text: "음식을 입에 넣으면 수저를 잠시 내려놓는다.", goal: .overeating, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D04", category: .eat, text: "한 입당 최소 20번 이상 꼭꼭 씹어먹는다.", goal: .overeating, context: .any, difficulty: 3, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D05", category: .eat, text: "식사시간 외에 배가 고프면 물을 마시고 5분 기다린다.", goal: .water, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D06", category: .eat, text: "식사 10분 전, 단백질이나 견과류 등을 소량 먹는다.", goal: .overeating, context: .dining, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D07", category: .eat, text: "배가 부르다는 생각이 들면 바로 수저를 내려놓는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D08", category: .eat, text: "식사를 마치자마자 가글을 한다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D09", category: .eat, text: "술 한 잔을 마실 때마다 물 한 잔을 마신다.", goal: .alcohol, context: .dining, difficulty: 2, notification: .evening, eventContingent: true),
        HabitRecord(code: "D10", category: .eat, text: "음식에 함께 있는 소스를 뿌리지 않고 찍어 먹는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D11", category: .eat, text: "식전에 따뜻한 티나 레몬물을 한 모금 마신다.", goal: .water, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D12", category: .eat, text: "밥 먹을 때 음료수 대신 물을 마신다.", goal: .water, context: .any, difficulty: 3, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D13", category: .eat, text: "술자리 첫 잔에는 물을 두 잔 마신다.", goal: .alcohol, context: .dining, difficulty: 1, notification: .evening, eventContingent: true),
        HabitRecord(code: "D14", category: .eat, text: "술자리에서 술 두 잔만 제로 음료로 대체한다.", goal: .alcohol, context: .dining, difficulty: 3, notification: .evening, eventContingent: true),
        HabitRecord(code: "D15", category: .eat, text: "배달 음식이 생각나면, 냉장고 속 재료를 먼저 떠올린다.", goal: .delivery, context: .diningDelivery, difficulty: 1, notification: .evening, eventContingent: true),
        HabitRecord(code: "D16", category: .eat, text: "외식 중에 채소나 단백질을 세 입 더 먹는다.", goal: .delivery, context: .dining, difficulty: 2, notification: .meal(slots: [.lunch, .dinner]), eventContingent: true),
        HabitRecord(code: "D17", category: .eat, text: "남은 한 주 배달음식 횟수를 (지난 주 - 1)회로 줄인다.", goal: .delivery, context: .diningDelivery, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D18", category: .eat, text: "술을 마시게 되면, 마시기 전에 물 두 잔을 먼저 마신다.", goal: .alcohol, context: .any, difficulty: 1, notification: .evening, eventContingent: true),
        HabitRecord(code: "D19", category: .eat, text: "술 안주로 채소류를 가장 먼저 먹는다.", goal: .alcohol, context: .any, difficulty: 2, notification: .evening, eventContingent: true),
        HabitRecord(code: "D20", category: .eat, text: "오늘 주량은 지난 번 먹은 술에서 -2잔으로 정한다.", goal: .alcohol, context: .any, difficulty: 3, notification: .evening, eventContingent: true),
        HabitRecord(code: "D21", category: .eat, text: "배달 음식이 당기면, 먼저 물 한 잔을 마시고 10분만 기다려본다.", goal: .delivery, context: .any, difficulty: 1, notification: .evening, eventContingent: true),
        HabitRecord(code: "D22", category: .eat, text: "외식, 배달 메뉴를 고를 때 최대한 덜 자극적인 음식을 선택한다.", goal: .delivery, context: .any, difficulty: 2, notification: .meal(slots: [.lunch, .dinner]), eventContingent: true),
        HabitRecord(code: "D23", category: .eat, text: "배달/외식이 생각나면, 정해진 예산과 약속을 생각한다.", goal: .delivery, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D24", category: .eat, text: "오늘은 물을 4잔 이상 마신다.", goal: .alcohol, context: .any, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D25", category: .eat, text: "저녁 식사 때는 물이나 차를 함께 마신다.", goal: .alcohol, context: .any, difficulty: 2, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D26", category: .eat, text: "오늘 마신 음료(물, 차, 술 등)을 모두 적어보며 하루를 돌아본다.", goal: .alcohol, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "D27", category: .eat, text: "냉장고 속 재료로 오늘 만들 수\n있는 메뉴가 있는지 먼저 확인한다", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D28", category: .eat, text: "전날 저녁, 다음날 먹을 도시락이나\n밑반찬을 미리 준비해둔다", goal: .delivery, context: .any, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "D29", category: .eat, text: "식사 전, 물 한 컵을 다 마신 뒤 수저를 든다.", goal: .water, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D30", category: .eat, text: "식사 전, 먹을 만큼만 접시에 덜어서 먹는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D31", category: .eat, text: "식사 시간이 15분 이상 되도록 천천히 먹는다.", goal: .overeating, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D32", category: .eat, text: "식사 중 한 번, 수저를 내려놓고 지금 배가 얼마나 찼는지 1~10점으로 매겨본다.", goal: .overeating, context: .any, difficulty: 3, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D33", category: .eat, text: "점심 먹고 5분 뒤에 물 한 컵을 채워 다 마신다.", goal: .water, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D34", category: .eat, text: "최소 한 끼는 밥은 반 공기만 먹고 반찬 위주로 먹는다.", goal: .overeating, context: .dining, difficulty: 2, notification: .meal(slots: [.lunch]), eventContingent: false),
        HabitRecord(code: "D35", category: .eat, text: "식사 전 밥 세 숟가락을 미리 덜어내고 먹는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D36", category: .eat, text: "배부르면 바로 물 한 잔을 마셔 식사를 끝낸다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D37", category: .eat, text: "저녁 8시, 술 대신 따뜻한 차나 물 한 잔으로 하루를 마무리한다.", goal: .alcohol, context: .dining, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "D38", category: .eat, text: "밥을 숟가락에 반만 떠서 먹는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D39", category: .eat, text: "아침에 일어나면 물 한 잔부터 마신다.", goal: .water, context: .any, difficulty: 1, notification: .meal(slots: [.breakfast]), eventContingent: false),
        HabitRecord(code: "D40", category: .eat, text: "하루 물 8잔을 채우도록, 식사 때마다 물을 2잔씩 마신다.", goal: .water, context: .any, difficulty: 3, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D41", category: .eat, text: "저녁 식사를 거르지 않고 제때 챙겨 먹는다.", goal: .alcohol, context: .dining, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D42", category: .eat, text: "저녁 메뉴는 짜거나 기름진 안주 같은 음식 대신 담백한 메뉴로 고른다.", goal: .alcohol, context: .dining, difficulty: 3, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D43", category: .eat, text: "저녁 8시가 되면 양치를 하고 '오늘 먹기 끝'을 선언한다.", goal: .delivery, context: .diningDelivery, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "D44", category: .eat, text: "점심 메뉴를 고를 때, 채소 반찬이 함께 나오는 메뉴를 고른다.", goal: .delivery, context: .dining, difficulty: 2, notification: .meal(slots: [.lunch]), eventContingent: false),
        HabitRecord(code: "D45", category: .eat, text: "점심이나 저녁 중 한 끼는 직접 차리거나 챙겨 온 음식으로 먹는다.", goal: .delivery, context: .diningDelivery, difficulty: 3, notification: .meal(slots: [.lunch, .dinner]), eventContingent: false),
        HabitRecord(code: "D46", category: .eat, text: "저녁 식사 전 물 한 컵을 먼저 마셔 갈증을 채운다.", goal: .alcohol, context: .any, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D47", category: .eat, text: "저녁 식사를 7시 전에 마치고, 이후에는 물이나 차만 마신다.", goal: .alcohol, context: .any, difficulty: 2, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D48", category: .eat, text: "오늘 하루는 술을 한 잔도 마시지 않는다.", goal: .alcohol, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D49", category: .eat, text: "저녁 8시, 오늘 배달·외식을 몇 번 했는지 세어본다.", goal: .delivery, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "D50", category: .eat, text: "끼니를 거르지 않고, 정해둔 식사 시간에 맞춰 먹는다.", goal: .delivery, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D51", category: .eat, text: "오늘 세 끼 중 두 끼 이상은 집에서 먹거나 직접 챙긴 음식으로 먹는다.", goal: .delivery, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D52", category: .eat, text: "저녁에 술 대신 무엇을 마실지 하나 정해둔다.", goal: .alcohol, context: .any, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "D53", category: .eat, text: "저녁 식사는 술 없이 밥과 반찬만으로 먹는다.", goal: .alcohol, context: .any, difficulty: 2, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D54", category: .eat, text: "이번 주에 술 마신 날을 세어보고, 남은 날은 다른 계획을 세운다.", goal: .alcohol, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "D55", category: .eat, text: "저녁 끼니는 집에 있는 밥과 반찬으로 해결한다.", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D56", category: .eat, text: "저녁 8시 이후 출출하면, 배달 대신 물 한 잔과 집에 있는 음식으로 해결한다.", goal: .delivery, context: .any, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "D57", category: .eat, text: "자기 전 양치를 마치면 물 반 컵을 마신다.", goal: .water, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "D58", category: .eat, text: "식사 전 알림이 오면, 물 반 컵을 마시고 식사를 준비한다.", goal: .water, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "D59", category: .eat, text: "저녁 식사 때 밥을 거르지 않고 챙겨 먹어, 빈속으로 저녁 시간을 보내지 않는다.", goal: .alcohol, context: .any, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "D60", category: .eat, text: "점심을 먹을 때, 밥과 반찬이 갖춰진 메뉴를 골라 오후 간식·배달 생각을 줄인다.", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: [.lunch]), eventContingent: false),

        // 환경 (E01~E57)
        HabitRecord(code: "E01", category: .environment, text: "밥을 평소보다 2/3 정도 줄여 담는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E02", category: .environment, text: "간식을 최대한 눈에 보이지 않는 곳에 넣어 둔다.", goal: .overeating, context: .home, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E03", category: .environment, text: "내일 먹을 건강식을 냉장고 앞쪽으로 꺼내둔다.", goal: .overeating, context: .home, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E04", category: .environment, text: "고칼로리 식품은 의자를 딛고 올라가는 높은 곳에 둔다.", goal: .overeating, context: .home, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E05", category: .environment, text: "배달 앱이 켜지면, 바로 결제하지 않고 장바구니에 담아둔 채 10분을 보낸다.", goal: .delivery, context: .diningDelivery, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E06", category: .environment, text: "식사 시작 후 딱 5분만 스마트폰을 잠시 뒤집어 둔다.", goal: .overeating, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E07", category: .environment, text: "자기 전 내일 입을 운동복을 보이는 곳에 둔다.", goal: .overeating, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "E08", category: .environment, text: "장을 볼 때 당류나 단백질 함량 중 하나를 꼭 비교해본다.", goal: .delivery, context: .any, difficulty: 2, notification: .beforeOuting, eventContingent: true),
        HabitRecord(code: "E09", category: .environment, text: "저녁 10시 이후에 집안을 최대한 어둡게 한다.", goal: .delivery, context: .home, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E10", category: .environment, text: "무언가 먹을 때는 서서 먹지 않고 앉아서 먹는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E11", category: .environment, text: "외출 시 물을 담을 텀블러를 챙긴다.", goal: .water, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E12", category: .environment, text: "지금까지 오늘 물을 몇 잔 마셨는지 세어본다.", goal: .water, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E13", category: .environment, text: "화장실에 다녀올 때마다 물을 한 모금 마신다.", goal: .water, context: .home, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E14", category: .environment, text: "자기 전, 거울 앞에서 내 모습을 가만히 바라본다.", goal: .overeating, context: .home, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E15", category: .environment, text: "술을 사 오면, 그날 바로 눈에 안 띄는 곳에 넣어둔다.", goal: .alcohol, context: .home, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E16", category: .environment, text: "집에 술이 있다면, 오늘 한 번 깊숙한 곳에 잘 보관되어 있는지 확인한다.", goal: .alcohol, context: .home, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E17", category: .environment, text: "술을 사게 되면, 가장 작은 사이즈를 고른다.", goal: .alcohol, context: .any, difficulty: 3, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E18", category: .environment, text: "마트나 편의점에 가기 전, 살 것만 적어서 가져간다.", goal: .delivery, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: true),
        HabitRecord(code: "E19", category: .environment, text: "물을 마신 후에는, 컵을 다시 눈에 잘 보이는 곳에 올려둔다.", goal: .water, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E20", category: .environment, text: "오늘 기억할 습관을 포스트잇에 적어 잘 보이는 곳에 붙인다.", goal: .overeating, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E21", category: .environment, text: "술이 사고 싶어지면, '오늘 꼭 필요한가' 한 번 더 생각한다.", goal: .alcohol, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E22", category: .environment, text: "술자리에서 귀가하면, 자기 전에 마실 물 한 잔을 머리맡에 둔다.", goal: .alcohol, context: .any, difficulty: 2, notification: .beforeArrival, eventContingent: true),
        HabitRecord(code: "E23", category: .environment, text: "배달 앱 알림을 꺼둔다.", goal: .delivery, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E24", category: .environment, text: "냉장고를 열 때마다, 안쪽 재료가 잘 보이도록 조금씩 정리한다.", goal: .delivery, context: .any, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E25", category: .environment, text: "냉장고를 열 때마다, 술이 아닌 물이나 음료를 먼저 꺼내 마신다.", goal: .alcohol, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E26", category: .environment, text: "주방 잘 보이는 곳에 이번 주 배달, 외식 횟수/예산을 적어 붙여둔다.", goal: .delivery, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E27", category: .environment, text: "식사 시, 반찬을 먹을 만큼만 두고 나머지는 멀리 밀어둔다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E28", category: .environment, text: "집에서는 소파나 침대가 아닌 정해진 한 자리에서만 먹는다.", goal: .overeating, context: .home, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E29", category: .environment, text: "집에서 TV나 영상을 볼 때는 손 닿는 곳에 간식 대신 물을 둔다.", goal: .overeating, context: .home, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "E30", category: .environment, text: "식사를 마치면 남은 음식을 바로 치워 눈앞을 비운다.", goal: .overeating, context: .home, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E31", category: .environment, text: "오늘 하루, 배달 앱을 한 번도 열지 않는다.", goal: .delivery, context: .diningDelivery, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E32", category: .environment, text: "식사할 때는 TV나 영상을 끄고 먹는다.", goal: .overeating, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E33", category: .environment, text: "저녁 8시, 손 닿는 곳에 있는 간식이나 음료를 치우고 물만 남겨둔다.", goal: .overeating, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "E34", category: .environment, text: "외출할 때, 집에서 챙긴 과일이나 삶은 달걀 같은 먹을거리 하나를 가방에 넣는다.", goal: .delivery, context: .any, difficulty: 2, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E35", category: .environment, text: "집에 있는 날에는 점심 한 끼를 집에 있는 재료로 해결한다.", goal: .delivery, context: .home, difficulty: 2, notification: .meal(slots: [.lunch]), eventContingent: false),
        HabitRecord(code: "E36", category: .environment, text: "식사 전, 먹는 자리 주변에 있는 과자나 간식을 치운다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E37", category: .environment, text: "외출 전, 물 한 컵을 마시고 나간다.", goal: .water, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E38", category: .environment, text: "오후 2시, 물컵이나 텀블러를 다시 가득 채워 둔다.", goal: .water, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E39", category: .environment, text: "집에서 TV나 휴대폰을 보는 동안, 물컵을 손 닿는 곳에 두고 마신다.", goal: .water, context: .home, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "E40", category: .environment, text: "오늘은 집에 간식을 새로 사 들이지 않는다.", goal: .overeating, context: .home, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E41", category: .environment, text: "집에서 저녁을 먹을 때, 술 대신 물병을 꺼내 옆에 둔다.", goal: .alcohol, context: .home, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "E42", category: .environment, text: "집에 오면 좋아하는 음악이나 영상을 먼저 틀어, 술 없이 쉬는 분위기를 만든다.", goal: .alcohol, context: .home, difficulty: 2, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "E43", category: .environment, text: "귀갓길에는 편의점이나 마트에 들르지 않고 바로 집으로 간다.", goal: .alcohol, context: .any, difficulty: 3, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "E44", category: .environment, text: "외출할 때 물을 담은 텀블러를 챙겨, 밖에서 음료를 사 먹지 않는다.", goal: .delivery, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E45", category: .environment, text: "커피나 음료를 마실 때마다, 물도 한 컵 같이 마신다.", goal: .water, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E46", category: .environment, text: "오후 2시, 오늘 먹은 간식을 떠올려보고 남은 하루 간식은 한 번으로 정한다.", goal: .overeating, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E47", category: .environment, text: "외출할 때 물을 담은 텀블러를 챙겨, 목마를 때 술·음료 대신 마신다.", goal: .alcohol, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "E48", category: .environment, text: "귀가 후 저녁에 할 일(샤워, 정리, 산책) 하나를 정해 바로 시작한다.", goal: .alcohol, context: .any, difficulty: 2, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "E49", category: .environment, text: "오늘은 배달 대신 집밥으로 먹을 메뉴를 정해 메모해 두고, 실제로 만들어 먹는다.", goal: .delivery, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E50", category: .environment, text: "식사 30분 전 알림이 오면, 배달 앱을 열기 전에 냉장고부터 열어본다.", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "E51", category: .environment, text: "저녁에 쉬는 자리 옆에 물이나 차를 둔다.", goal: .alcohol, context: .any, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "E52", category: .environment, text: "오후 2시, 오늘 저녁을 집에서 먹을지 정하고 필요한 재료가 있는지 확인한다.", goal: .delivery, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "E53", category: .environment, text: "저녁 8시, 내일 아침에 마실 물 한 컵을 머리맡에 미리 떠둔다.", goal: .water, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "E54", category: .environment, text: "집에 오면 물컵에 물을 채워 자주 앉는 자리에 둔다.", goal: .water, context: .any, difficulty: 1, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "E55", category: .environment, text: "저녁 8시, 냉장고 맨 앞칸에 물이나 차를 놓아 술보다 먼저 손이 가게 한다.", goal: .alcohol, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "E56", category: .environment, text: "퇴근 30분 전 알림이 오면, 오늘 저녁 집에서 할 일 하나(산책, 샤워, 영상 보기)를 메모장에 적어 둔다.", goal: .alcohol, context: .any, difficulty: 1, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "E57", category: .environment, text: "집에 오면 냉장고에서 저녁에 먹을 재료 하나를 먼저 꺼내 둔다.", goal: .delivery, context: .any, difficulty: 1, notification: .beforeArrival, eventContingent: false),

        // 운동 (X01~X60)
        HabitRecord(code: "X01", category: .exercise, text: "3층 이하 이동 시, 엘리베이터 대신 계단을 이용한다.", goal: .overeating, context: .office, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X02", category: .exercise, text: "전화가 오면 무조건 일어나 주변을 걷는다.", goal: .overeating, context: .office, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X03", category: .exercise, text: "양치질하는 동안 스쿼트 10개를 한다.", goal: .overeating, context: .any, difficulty: 3, notification: .meal(slots: [.breakfast, .dinner]), eventContingent: false),
        HabitRecord(code: "X04", category: .exercise, text: "귀가 중 버스나 지하철 이용 시, 한 정거장 먼저 내린다.", goal: .overeating, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X05", category: .exercise, text: "식사 후 바로 일어나 5분 동안 걷는다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "X06", category: .exercise, text: "신호등 빨간불 대기 시 발꿈치를 10번 들었다 내린다.", goal: .overeating, context: .any, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X07", category: .exercise, text: "앉은 지 50분이 지나면, 자리에서 일어나 가볍게 기지개를 켠다.", goal: .overeating, context: .office, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X08", category: .exercise, text: "오전·오후 각 1번, 자리에서 일어나 제자리 걸음을 30초 한다.", goal: .overeating, context: .office, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X09", category: .exercise, text: "TV나 스마트폰 광고 타임에 스쿼트 5개를 한다.", goal: .overeating, context: .home, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "X10", category: .exercise, text: "의자에 앉아 있을 때, 딱 5분간 배에 힘 주는 연습을 한다.", goal: .overeating, context: .office, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X11", category: .exercise, text: "물을 채우는 컵이나 텀블러를 눈에 보이는 곳에 둔다.", goal: .water, context: .any, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X12", category: .exercise, text: "1시간에 한 번씩 물을 채우거나 먹는다.", goal: .water, context: .office, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X13", category: .exercise, text: "물을 마시러 갈 때는 일부러 가장 먼 정수기나 주방까지 걸어서 다녀온다.", goal: .water, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X14", category: .exercise, text: "술자리 후 귀가 시, 물을 3컵 이상 마신다.", goal: .alcohol, context: .dining, difficulty: 1, notification: .beforeArrival, eventContingent: true),
        HabitRecord(code: "X15", category: .exercise, text: "술자리가 있으면, 밖에서 10분 정도 더 걷는다.", goal: .alcohol, context: .dining, difficulty: 2, notification: .meal(slots: [.breakfast]), eventContingent: true),
        HabitRecord(code: "X16", category: .exercise, text: "술을 마신 다음 날은 30분 이상 걷기를 실천한다.", goal: .alcohol, context: .dining, difficulty: 3, notification: .fixedDaily, eventContingent: true),
        HabitRecord(code: "X17", category: .exercise, text: "배달 음식이 당기면, 먼저 집 앞을 5분 걷고 온다.", goal: .delivery, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: true),
        HabitRecord(code: "X18", category: .exercise, text: "1km 이내 거리는 무조건 도보로 이동한다.", goal: .delivery, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X19", category: .exercise, text: "집 앞에서 두 번째로 먼 마트나 편의점에 가서 장을 본다.", goal: .delivery, context: .any, difficulty: 3, notification: .beforeOuting, eventContingent: true),
        HabitRecord(code: "X20", category: .exercise, text: "1시간마다 물 마시기 알람을 맞춰놓는다.", goal: .water, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X21", category: .exercise, text: "술자리 전, 미리 5분 스트레칭으로 몸을 풀어둔다.", goal: .alcohol, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: true),
        HabitRecord(code: "X22", category: .exercise, text: "술을 마신 다음날 아침, 스트레칭을 10분 한다.", goal: .alcohol, context: .any, difficulty: 2, notification: .evening, eventContingent: true),
        HabitRecord(code: "X23", category: .exercise, text: "술을 마신 다음날 아침은 최대한 가볍게 먹는다.", goal: .alcohol, context: .any, difficulty: 3, notification: .meal(slots: [.breakfast]), eventContingent: true),

        // 신규 13개 (초록 배경) — 전부 event_contingent=아니오(항상 가능) + context=무관
        // 술 줄이기 (무계획·무이벤트 실행 가능)
        
        HabitRecord(code: "X24", category: .exercise, text: "퇴근 후 집에 오면, 좋아하는 노래 한 곡 동안 몸을 움직이며 하루를 마무리한다.", goal: .alcohol, context: .any, difficulty: 1, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "X25", category: .exercise, text: "저녁 식사 후 15분간 집 근처를 산책한다.", goal: .alcohol, context: .any, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "X26", category: .exercise, text: "저녁 시간에는 30분 이상\n걷기 운동을 실천한다", goal: .alcohol, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "X27", category: .exercise, text: "저녁 식사 준비 전, 냉장고를\n확인하며 집 안을 한 바퀴 걷는다", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "X28", category: .exercise, text: "저녁 식사 후에는 배달 앱 대신\n30분 산책으로 소화시킨다", goal: .delivery, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "X29", category: .exercise, text: "점심을 먹은 뒤 10분은 회사 근처를 걷는다.", goal: .overeating, context: .office, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X30", category: .exercise, text: "화장실에 갈 때는 일부러 조금 더 먼 화장실을 이용한다.", goal: .overeating, context: .office, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X31", category: .exercise, text: "식사 후 10분 동안은 앉거나 눕지 않고 서서 움직인다.", goal: .overeating, context: .any, difficulty: 3, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "X32", category: .exercise, text: "10분 이내 거리는 버스나 차 대신 걸어서 간다.", goal: .overeating, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X33", category: .exercise, text: "식사 후 자리에서 일어나 기지개를 켜고 허리를 좌우로 10번 돌린다.", goal: .overeating, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "X34", category: .exercise, text: "집에 돌아와 앉기 전, 제자리에서 팔 벌려 뛰기를 10번 한다.", goal: .overeating, context: .any, difficulty: 1, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "X35", category: .exercise, text: "의자에 앉은 채로 무릎을 펴서 다리를 10초씩 들어 올린다.", goal: .overeating, context: .office, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X36", category: .exercise, text: "오후 2시, 커피를 사러 가는 대신 5분 동안 복도나 건물 밖을 걷고 온다.", goal: .overeating, context: .office, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X37", category: .exercise, text: "저녁 8시, TV나 휴대폰을 보기 전에 스트레칭을 5분 한다.", goal: .overeating, context: .home, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "X38", category: .exercise, text: "출근해서 자리에 앉기 전, 가볍게 스쿼트 5개를 한다.", goal: .overeating, context: .office, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "X39", category: .exercise, text: "물을 뜨러 갈 때 한 번에 가득 채우지 말고, 반 컵씩 자주 다녀온다.", goal: .water, context: .any, difficulty: 1, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X40", category: .exercise, text: "화장실에 다녀올 때 물 한 컵을 마시고, 한 바퀴 돌아 자리로 온다.", goal: .water, context: .office, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X41", category: .exercise, text: "점심시간에 물 500ml를 들고, 다 마실 때까지 10분 이상 걷는다.", goal: .water, context: .any, difficulty: 3, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X42", category: .exercise, text: "집에 오면 소파에 앉기 전에 스쿼트 10개를 먼저 한다.", goal: .alcohol, context: .dining, difficulty: 1, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "X43", category: .exercise, text: "저녁을 먹기 전, 10분 동안 동네를 걷는다.", goal: .alcohol, context: .dining, difficulty: 2, notification: .meal(slots: [.dinner]), eventContingent: false),
        HabitRecord(code: "X44", category: .exercise, text: "퇴근 후 바로 집에 들어가지 않고 20분 걷고 들어간다.", goal: .alcohol, context: .dining, difficulty: 3, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "X45", category: .exercise, text: "점심 후 카페나 편의점 대신 주변을 5분 걷는다.", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: [.lunch]), eventContingent: false),
        HabitRecord(code: "X46", category: .exercise, text: "식사 후 배달 앱을 보는 대신, 10분 동안 걸으며 소화시킨다.", goal: .delivery, context: .any, difficulty: 2, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "X47", category: .exercise, text: "외출했다 돌아올 때, 한 정거장 먼저 내리거나 10분 더 걸어서 온다.", goal: .delivery, context: .any, difficulty: 3, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "X48", category: .exercise, text: "일어날 때마다 물 한 모금을 마시고, 앉기 전 허리를 좌우로 5번 돌린다.", goal: .water, context: .any, difficulty: 2, notification: .fixedDaily, eventContingent: false),
        HabitRecord(code: "X49", category: .exercise, text: "저녁 8시, 술 대신 제자리 걷기를 5분 한다.", goal: .alcohol, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "X50", category: .exercise, text: "자기 전, 가벼운 스트레칭을 10분 한다.", goal: .alcohol, context: .any, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "X51", category: .exercise, text: "저녁 8시, 술 생각이 날 시간에 스쿼트·플랭크 같은 근력 운동을 15분 한다.", goal: .alcohol, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "X52", category: .exercise, text: "집에 도착하기 전, 집 근처를 5분 더 걷고 들어간다.", goal: .alcohol, context: .any, difficulty: 1, notification: .beforeArrival, eventContingent: false),
        HabitRecord(code: "X53", category: .exercise, text: "저녁 8시, 좋아하는 영상을 보며 스쿼트나 제자리 걷기를 10분 한다.", goal: .alcohol, context: .any, difficulty: 2, notification: .evening, eventContingent: false),
        HabitRecord(code: "X54", category: .exercise, text: "저녁 8시, 20분 동안 빠르게 걷거나 홈트레이닝을 한다.", goal: .alcohol, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "X55", category: .exercise, text: "식사 후 설거지는 미루지 않고 바로 서서 끝낸다.", goal: .delivery, context: .any, difficulty: 1, notification: .meal(slots: MealSlot.allCases), eventContingent: false),
        HabitRecord(code: "X56", category: .exercise, text: "저녁 8시, 야식 대신 15분 동안 동네를 걷는다.", goal: .delivery, context: .any, difficulty: 3, notification: .evening, eventContingent: false),
        HabitRecord(code: "X57", category: .exercise, text: "영상 한 편이 끝나면 물 한 컵을 마시고, 1분간 제자리 걷기를 한다.", goal: .water, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "X58", category: .exercise, text: "외출하면 챙긴 물을 한 모금 마시고, 처음 5분은 빠르게 걷는다.", goal: .water, context: .any, difficulty: 1, notification: .beforeOuting, eventContingent: false),
        HabitRecord(code: "X59", category: .exercise, text: "저녁 8시, 술 대신 벽에 기대 팔굽혀펴기를 10개 한다.", goal: .alcohol, context: .any, difficulty: 1, notification: .evening, eventContingent: false),
        HabitRecord(code: "X60", category: .exercise, text: "저녁 8시, 야식 대신 3분간 제자리 걷기를 한다.", goal: .delivery, context: .any, difficulty: 1, notification: .evening, eventContingent: false)
    ]
}

// MARK: - 유형(8종) → context / 우선 목표 / 난이도 시작값 (유형매핑 시트)

struct TypeMapping {
    let context: HabitContext
    let priorityGoal: TargetGoal
    let startDifficulty: Int

    static func mapping(for type: CatType) -> TypeMapping {
        switch type {
        case .type1: return TypeMapping(context: .any, priorityGoal: .overeating, startDifficulty: 2)
        case .type2: return TypeMapping(context: .dining, priorityGoal: .alcohol, startDifficulty: 1)
        case .type3: return TypeMapping(context: .any, priorityGoal: .overeating, startDifficulty: 1)
        case .type4: return TypeMapping(context: .office, priorityGoal: .delivery, startDifficulty: 2)
        case .type5: return TypeMapping(context: .home, priorityGoal: .overeating, startDifficulty: 1)
        case .type6: return TypeMapping(context: .diningDelivery, priorityGoal: .delivery, startDifficulty: 1)
        case .type7: return TypeMapping(context: .home, priorityGoal: .overeating, startDifficulty: 1)
        case .type8: return TypeMapping(context: .office, priorityGoal: .water, startDifficulty: 1)
        }
    }
}

// MARK: - 기간별 난이도 전개 (난이도커브 시트)

enum DifficultyCurve {
    // base: 기본 허용 난이도 상한 / max: 지난주 완료율이 높은 카테고리가 올라갈 수 있는 상한
    static func caps(week: Int, totalWeeks: Int) -> (base: Int, max: Int) {
        switch totalWeeks {
        case 2:
            return (1, 1)                       // 쉬운 성공 경험 반복, 난이도 상승 없음
        case 4:
            return week <= 2 ? (1, 1) : (2, 2)  // 기초 다지기 → 습관 스태킹
        default: // 6주
            if week <= 2 { return (1, 1) }
            if week <= 4 { return (2, 2) }
            return (2, 3)                       // 완료율 높은 카테고리만 3까지 상승
        }
    }
}
