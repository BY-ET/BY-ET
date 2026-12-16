import Foundation

/// 고양이 유형 8종 (식별자, rawValue는 그대로 이름으로 사용)
enum CatType: String, CaseIterable {
    case type1 = "에너지가 넘쳐흐르는 파워 고양이"
    case type2 = "존재감 뚜렷한 인싸 고양이"
    case type3 = "자기관리의 정석 갓생 고양이"
    case type4 = "묵묵하게 달리는 열정 고양이"
    case type5 = "안락한 삶을 누리는 귀족 고양이"
    case type6 = "태어난 김에 사는 하루살이 고양이"
    case type7 = "숨만 쉬어도 행복한 집수니 고양이"
    case type8 = "매일이 고달픈 생존형 고양이"
}

/// 기준별 O/X 판정 결과
struct CategoryJudgement {
    let category: QuestionCategory
    let score: Int      // 0~5
    let isPositive: Bool // 3점 이상 -> true(O), 2점 이하 -> false(X)
}

struct SurveyResultCalculator {

    /// 답변 배열을 받아서 최종 고양이 유형을 계산
    static func calculate(from answers: [UserAnswer]) -> (catType: CatType, judgements: [CategoryJudgement]) {
        let judgements = QuestionCategory.allCases.map { category -> CategoryJudgement in
            let score = answers
                .filter { $0.category == category }
                .reduce(0) { $0 + $1.selectedOption.score }
            return CategoryJudgement(category: category, score: score, isPositive: score >= 3)
        }

        let exercise = judgements.first { $0.category == .exercise }?.isPositive ?? false
        let appetite = judgements.first { $0.category == .appetite }?.isPositive ?? false
        let environment = judgements.first { $0.category == .environment }?.isPositive ?? false

        let catType: CatType
        switch (exercise, appetite, environment) {
        case (true, true, true):    catType = .type1
        case (true, true, false):   catType = .type2
        case (true, false, true):   catType = .type3
        case (true, false, false):  catType = .type4
        case (false, true, true):   catType = .type5
        case (false, true, false):  catType = .type6
        case (false, false, true):  catType = .type7
        case (false, false, false): catType = .type8
        }

        return (catType, judgements)
    }
}

// MARK: - 유형별 콘텐츠 (이미지, 설명)

struct StyledRun {
    enum Style { case normal, p400, p500 }
    let text: String
    let style: Style
}

struct ContentSection: Identifiable {
    let id = UUID()
    let title: String
    let body: String
    let bodyRuns: [StyledRun]?
    let imageName: String?

    init(title: String, body: String, bodyRuns: [StyledRun]? = nil, imageName: String? = nil) {
        self.title = title
        self.body = body
        self.bodyRuns = bodyRuns
        self.imageName = imageName
    }
}

struct CatTypeContent {
    let imageName: String
    let circleImageName: String
    let quote: String
    let sections: [ContentSection]
}

struct CatTypeRepository {
    static let contents: [CatType: CatTypeContent] = [
        .type1: CatTypeContent(
            imageName: "type1_에너지",
            circleImageName: "c_type1_에너지",
            quote: "\"열심히 움직이는 것도, 먹는 것도 좋아하는 당신은 건강한 매력의 소유자입니다.\"",
            sections: [
                ContentSection(
                    title: "몸을 움직이는 게 자연스러운 신체와 환경",
                    body: " 00님은 이미 활동적인 라이프스타일이 몸에 배어 있어요. 특별한 결심 없이도 운동 혹은 몸을 움직이는 것을 즐기며, 땀 흘리는 것에서 성취감을 느껴요. 이미 가지고 있는 꾸준히 움직이는 습관이 신체 관리의 가장 든든한 기반이 되어 줄 거예요.\n\n 주변 환경도 든든히 받쳐주는 편이에요. 가족이나 친구들도 건강한 생활을 지향하며 함께하고, 생활 반경 내에서 헬스, 러닝 등의 운동을 실천하거나 균형 잡힌 식단을 챙겨 먹을 수 있는 옵션들이 잘 갖춰져 있죠. 좋은 환경은 큰 의지를 요구하지 않고도 충분히 좋은 습관을 유지하게 도와줄 수 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 이미 ", style: .normal),
                        StyledRun(text: "활동적인 라이프스타일", style: .p400),
                        StyledRun(text: "이 몸에 배어 있어요. 특별한 결심 없이도 운동 혹은 몸을 움직이는 것을 즐기며, 땀 흘리는 것에서 성취감을 느껴요.이미 가지고 있는 ", style: .normal),
                        StyledRun(text: "꾸준히 움직이는 습관", style: .p500),
                        StyledRun(text: "이 신체 관리의 가장 든든한 기반이 되어 줄 거예요.\n\n 주변 ", style: .normal),
                        StyledRun(text: "환경도 든든히 받쳐주는 편", style: .p400),
                        StyledRun(text: "이에요. 가족이나 친구들도 건강한 생활을 지향하며 함께하고, 생활 반경 내에서 헬스, 러닝 등의 운동을 실천하거나 균형 잡힌 식단을 챙겨 먹을 수 있는 옵션들이 잘 갖춰져 있죠.", style: .normal),
                        StyledRun(text: "좋은 환경", style: .p500),
                        StyledRun(text: "은 큰 의지를 요구하지 않고도 충분히 ", style: .normal),
                        StyledRun(text: "좋은 습관", style: .p500),
                        StyledRun(text: "을 유지하게 도와줄 수 있어요.", style: .normal),
                    ],
                    imageName: "result1-1"
                ),
                ContentSection(
                    title: "건강하지만 조심할 필요는 있다, '보상 심리'",
                    body: " 00님은 움직이는 것 만큼이나 먹는 것에서도 큰 행복을 느끼는 편이에요. 열심히 움직이거나 운동한 날에 열량이 높거나 자극적인 음식을 찾는 경우가 많아요. 이건 노력한 스스로에게 무언가를 주고 싶은 자연스러운 심리예요.\n\n 다만 이러한 보상 심리로 인해 왕성해지는 식욕이 다이어트의 장애물이 될 수 있어요. '이 정도는 살 안 쪄'라고 생각하며 먹는 양이 조금씩 늘어날 수 있어요. 통곡물빵, 육류, 과일 등 아무리 좋은 음식일 지라도, 전체 섭취량이 늘어나면 하루 전체의 균형을 흔들기도 해요. 하루에 먹은 양을 가볍게 떠올려 본다면 한결 편하게 조절할 수 있을 거예요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 움직이는 것 만큼이나 ", style: .normal),
                        StyledRun(text: "먹는 것에서도 큰 행복을 느끼는 편", style: .p400),
                        StyledRun(text: "이에요. 열심히 움직이거나 운동한 날에 열량이 높거나 자극적인 음식을 찾는 경우가 많아요. 이건 노력한 스스로에게 무언가를 주고 싶은 자연스러운 심리예요.\n\n 다만 이러한 ", style: .normal),
                        StyledRun(text: "보상 심리", style: .p400),
                        StyledRun(text: "로 인해 왕성해지는 식욕이 다이어트의 ", style: .normal),
                        StyledRun(text: "장애물", style: .p500),
                        StyledRun(text: "이 될 수 있어요. '이 정도는 살 안 쪄'라고 생각하며 먹는 양이 조금씩 늘어날 수 있어요. 통곡물빵, 육류, 과일 등 아무리 좋은 음식일 지라도, ", style: .normal),
                        StyledRun(text: "전체 섭취량이 늘어나면", style: .p400),
                        StyledRun(text: " 하루 전체의 균형을 흔들기도 해요. 하루에 먹은 양을 가볍게 떠올려 본다면 한결 편하게 조절할 수 있을 거예요.", style: .normal),
                    ],
                    imageName: "result1-2"
                )
            ]
        ),
        .type2: CatTypeContent(
            imageName: "type2_존재감",
            circleImageName: "c_type2_존재감",
            quote: "\"운동도, 회식 자리도 빠지지 않는 당신은 이 구역의 진정한 마당발입니다.\"",
            sections: [
                ContentSection(
                    title: "넘치는 활력과 사람을 끌어당기는 매력",
                    body: " 00님은 하루를 바쁘고 역동적으로 보내는 유형이에요. 에너지가 넘쳐서 몸을 움직이는 것도 좋아하고, 일도 운동도 열정적으로 해내요. \u{201C}시간 없어서 운동 못 해\u{201D}보다는 \u{201C}약속 전에 운동하고 가야지\u{201D}가 더 어울리는 타입이죠.\n\n 사람들과 어울리는 시간에서 힘을 얻는 만큼 주변에 좋은 에너지를 나눠 주는 것도 큰 장점이에요. 다만 야근, 회식, 모임처럼 먹을 기회가 자주 찾아오다 보니, 분위기를 깨기 싫어서 있는 대로 먹는 순간도 많아요. 이건 나쁜 의지 때문이 아니라 좋은 성격 때문에 생기는 일이에요. 활기찬 에너지가 매력이지만, 다이어트와는 자주 부딪히는 지점이 되기도 해요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 하루를 ", style: .normal),
                        StyledRun(text: "바쁘고 역동적으로 보내는", style: .p400),
                        StyledRun(text: " 유형이에요. 에너지가 넘쳐서 몸을 움직이는 것도 좋아하고, 일도 운동도 ", style: .normal),
                        StyledRun(text: "열정적으로", style: .p500),
                        StyledRun(text: " 해내요. \u{201C}시간 없어서 운동 못 해\u{201D}보다는 \u{201C}약속 전에 운동하고 가야지\u{201D}가 더 어울리는 타입이죠.\n\n 사람들과 어울리는 시간에서 힘을 얻는 만큼 주변에 ", style: .normal),
                        StyledRun(text: "좋은 에너지", style: .p400),
                        StyledRun(text: "를 나눠 주는 것도 큰 장점이에요. 다만 야근, 회식, 모임처럼 먹을 기회가 자주 찾아오다 보니, 분위기를 깨기 싫어서 있는 대로 먹는 순간도 많아요. 이건 나쁜 의지 때문이 아니라 좋은 성격 때문에 생기는 일이에요. ", style: .normal),
                        StyledRun(text: "활기찬 에너지가 매력", style: .p400),
                        StyledRun(text: "이지만, 다이어트와는 자주 부딪히는 지점이 되기도 해요.", style: .normal),
                    ],
                    imageName: "result2-1"
                ),
                ContentSection(
                    title: "활력 넘치지만 방심은 금물, '선'을 지키는 방법",
                    body: " 00님이 열심히 운동하는데도 체지방이 고민이라면, 모임에서 먹는 양이 생각보다 많을 가능성이 있어요. 기분 좋게 모임에 가면 술과 안주가 평소보다 많이 들어가기 쉬운데, 그럴 때마다 '내 의지가 이것밖에 안 되나' 하며 스스로를 탓하기도 하죠.\n\n 하지만 사회생활을 줄일 필요는 없어요. 모임이 있는 날에는 조금 든든하게 미리 먹고 가는 것만으로도 조절이 훨씬 편해져요. 혹은 술과 음료를 번갈아 마시는 것처럼 작은 속도 조절만 해도, 모임을 충분히 즐기면서 몸도 챙길 수 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님이 열심히 운동하는데도 체지방이 고민이라면, ", style: .normal),
                        StyledRun(text: "모임에서 먹는 양", style: .p400),
                        StyledRun(text: "이 생각보다 많을 가능성이 있어요. 기분 좋게 모임에 가면 술과 안주가 평소보다 많이 들어가기 쉬운데, 그럴 때마다 '내 의지가 이것밖에 안 되나' 하며 스스로를 탓하기도 하죠.\n\n 하지만 사회생활을 줄일 필요는 없어요. 모임이 있는 날에는 조금 ", style: .normal),
                        StyledRun(text: "든든하게 미리 먹고", style: .p400),
                        StyledRun(text: " 가는 것만으로도 조절이 훨씬 편해져요. 혹은 술과 음료를 번갈아 마시는 것처럼 ", style: .normal),
                        StyledRun(text: "작은 속도 조절", style: .p500),
                        StyledRun(text: "만 해도, 모임을 충분히 즐기면서 몸도 챙길 수 있어요.", style: .normal),
                    ],
                    imageName: "result2-2"
                )
            ]
        ),
        .type3: CatTypeContent(
            imageName: "type3_자기관리",
            circleImageName: "c_type3_자기관리",
            quote: "\"균형 있는 식단, 규칙적인 운동. 남들에겐 도전이지만 숨 쉬듯 자연스러운 일상의 소유자입니다.\"",
            sections: [
                ContentSection(
                    title: "숨 쉬듯 자연스러운, 그야말로 균형 잡힌 '갓생'",
                    body: " 00님은 다이어트를 이상적인 밸런스로 해낼 수 있는 모범생 같은 유형이에요. 남들은 큰 마음을 먹어야 시작할 수 있는 일이 이미 습관으로 자리 잡혀 있죠. 운동을 숙제처럼 여기지 않고, 하루의 시작이나 끝에 개운하게 스트레스를 푸는 루틴으로 즐기고 있어요.\n\n 건강한 한 끼를 위해 준비하고, 여가 시간에 건강하게 몸과 마음을 채우는 방법을 알고 있어요. 무엇보다 큰 강점은 음식에 휘둘리지 않는다는 점이에요. 스트레스를 받아도 폭식 대신 본인만의 방법으로 풀고, \u{201C}배부르면 그만 먹는다\u{201D}는 감각을 이미 가지고 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 다이어트를 ", style: .normal),
                        StyledRun(text: "이상적인 밸런스", style: .p400),
                        StyledRun(text: "로 해낼 수 있는 모범생 같은 유형이에요. 남들은 큰 마음을 먹어야 시작할 수 있는 일이 이미 습관으로 자리 잡혀 있죠. 운동을 숙제처럼 여기지 않고, 하루의 시작이나 끝에 개운하게 ", style: .normal),
                        StyledRun(text: "스트레스를 푸는 루틴", style: .p500),
                        StyledRun(text: "으로 즐기고 있어요.\n\n 건강한 한 끼를 위해 준비하고, 여가 시간에 ", style: .normal),
                        StyledRun(text: "건강하게 몸과 마음을 채우는", style: .p400),
                        StyledRun(text: " 방법을 알고 있어요. 무엇보다 큰 강점은 음식에 휘둘리지 않는다는 점이에요. 스트레스를 받아도 폭식 대신 ", style: .normal),
                        StyledRun(text: "본인만의 방법", style: .p500),
                        StyledRun(text: "으로 풀고, \u{201C}배부르면 그만 먹는다\u{201D}는 감각을 이미 가지고 있어요.", style: .normal),
                    ],
                    imageName: "result3-1"
                ),
                ContentSection(
                    title: "완벽해서 생기는 위험, '강박'과 '연료 부족'의 경계",
                    body: " 00님의 너무 완벽한 루틴이 때로는 스스로를 가두기도 해요. 운동 계획은 그대로인데 입맛이 없는 날에 끼니는 가볍게 때우고 운동을 강행하게 되는 순간이 생길 수 있어요. 몸이 보내는 휴식이나 영양 보충의 신호보다 \u{2018}오늘 정한 운동량 채우기\u{2019} 등의 루틴이 더 중요해지면, 건강을 위한 행동이 오히려 몸을 더 지치게 할 수 있어요.\n\n 활동량에 비해 식사량이 적으면 몸의 에너지나 기운이 떨어지는 느낌이 들 수 있어요. 그래서 완벽하게 지키는 것보다 컨디션을 살피는 여유가 오히려 오래가는 루틴을 만들어 줘요. 컨디션이 계속 떨어진다고 느껴진다면 잠시 멈추고, 되돌아보고 점검하는 과정도 필요해요.",
                    bodyRuns: [
                        StyledRun(text: " 00님의 ", style: .normal),
                        StyledRun(text: "너무 완벽한 루틴", style: .p400),
                        StyledRun(text: "이 때로는 스스로를 가두기도 해요. 운동 계획은 그대로인데 입맛이 없는 날에 끼니는 가볍게 때우고 운동을 강행하게 되는 순간이 생길 수 있어요. 몸이 보내는 휴식이나 영양 보충의 신호보다 \u{2018}오늘 정한 운동량 채우기\u{2019} 등의 루틴이 더 중요해지면, 건강을 위한 행동이 오히려 ", style: .normal),
                        StyledRun(text: "몸을 더 지치게", style: .p500),
                        StyledRun(text: " 할 수 있어요.\n\n 활동량에 비해 ", style: .normal),
                        StyledRun(text: "식사량이 적으면", style: .p400),
                        StyledRun(text: " 몸의 에너지나 기운이 떨어지는 느낌이 들 수 있어요. 그래서 완벽하게 지키는 것보다 ", style: .normal),
                        StyledRun(text: "컨디션을 살피는 여유", style: .p500),
                        StyledRun(text: "가 오히려 오래가는 루틴을 만들어 줘요. 컨디션이 계속 떨어진다고 느껴진다면 잠시 멈추고, 되돌아보고 점검하는 과정도 필요해요.", style: .normal),
                    ],
                    imageName: "result3-2"
                )
            ]
        ),
        .type4: CatTypeContent(
            imageName: "type4_묵묵하게",
            circleImageName: "c_type4_묵묵하게",
            quote: "\"폭풍우가 몰아쳐도 당신은 나만의 속도로 묵묵히 달리는 고독한 러너입니다.\"",
            sections: [
                ContentSection(
                    title: "최악의 조건도 뚫고 나가는 '강철 멘탈'",
                    body: " 00님은 정신력이 강한 편이에요. 환경 탓을 하며 포기하는 주위 사람과는 다르게, 운동화 끈을 다시 조여 매죠. 야근이 많거나 시간이 없어도 틈을 내서 움직이고, 그 땀방울에서 위로를 얻어요. 운동이 다이어트 수단을 넘어, 힘든 현실을 버티게 해 주는 나만의 시간이자 자신과의 약속이에요.\n\n 식욕이나 스트레스에 쉽게 휘둘리지 않는 것도 강점이에요. 스트레스를 받아도 폭식하기보다는 입맛이 떨어져 끼니를 거르거나, 바쁠 때는 간단하게 배만 채우기도 하죠. 이런 절제력은 분명한 힘이지만, 때로는 필요한 만큼의 식사까지 놓치게 만들 수 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 ", style: .normal),
                        StyledRun(text: "정신력이 강한", style: .p400),
                        StyledRun(text: " 편이에요. 환경 탓을 하며 포기하는 주위 사람과는 다르게, 운동화 끈을 다시 조여 매죠. 야근이 많거나 시간이 없어도 틈을 내서 움직이고, 그 땀방울에서 위로를 얻어요. 운동이 다이어트 수단을 넘어, 힘든 현실을 버티게 해 주는 나만의 시간이자 ", style: .normal),
                        StyledRun(text: "자신과의 약속", style: .p500),
                        StyledRun(text: "이에요.\n\n 식욕이나 스트레스에 ", style: .normal),
                        StyledRun(text: "쉽게 휘둘리지 않는", style: .p400),
                        StyledRun(text: " 것도 강점이에요. 스트레스를 받아도 폭식하기보다는 입맛이 떨어져 끼니를 거르거나, 바쁠 때는 간단하게 배만 채우기도 하죠. 이런 절제력은 분명한 힘이지만, 때로는 필요한 만큼의 식사까지 놓치게 만들 수 있어요.", style: .normal),
                    ],
                    imageName: "result4-1"
                ),
                ContentSection(
                    title: "열심히 달리는 몸에 필요한 연료 챙기기",
                    body: " 00님처럼 운동을 열심히 할수록 몸에는 충분한 에너지와 영양이 필요해요. 그런데 활동량은 많은데 식욕이 없고 바쁜 날이 이어지면, 편의점 김밥 한 줄이나 샌드위치 하나로 하루를 버티기도 해요.그렇게 식사량이 부족한 상태가 이어지면 열심히 운동해도 몸에 피로가 누적될 수 있어요.\n\n 운동에 쏟는 열정만큼 식사 환경을 챙기는 데도 조금만 에너지를 나눠 보세요. 주변에 건강한 선택지가 적고 챙겨 주는 사람이 없다면 눈앞의 인스턴트 음식으로 허기를 채우기 쉬워요. 완벽하게 챙기지 않아도 괜찮으니, 편의점에서 단백질이 들어간 음식 하나만 더해봐도 달라지는 걸 느낄 수 있을 거예요.",
                    bodyRuns: [
                        StyledRun(text: " 00님처럼 운동을 열심히 할수록 몸에는 ", style: .normal),
                        StyledRun(text: "충분한 에너지와 영양이 필요", style: .p400),
                        StyledRun(text: "해요. 그런데 활동량은 많은데 식욕이 없고 바쁜 날이 이어지면, 편의점 김밥 한 줄이나 샌드위치 하나로 하루를 버티기도 해요.그렇게 식사량이 부족한 상태가 이어지면 열심히 운동해도 몸에 ", style: .normal),
                        StyledRun(text: "피로가 누적", style: .p500),
                        StyledRun(text: "될 수 있어요.\n\n 운동에 쏟는 열정만큼 ", style: .normal),
                        StyledRun(text: "식사 환경", style: .p500),
                        StyledRun(text: "을 챙기는 데도 조금만 에너지를 나눠 보세요. 주변에 건강한 선택지가 적고 챙겨 주는 사람이 없다면 눈앞의 인스턴트 음식으로 허기를 채우기 쉬워요. ", style: .normal),
                        StyledRun(text: "완벽하게 챙기지 않아도 괜찮으니", style: .p400),
                        StyledRun(text: ", 편의점에서 단백질이 들어간 음식 하나만 더해봐도 달라지는 걸 느낄 수 있을 거예요.", style: .normal),
                    ],
                    imageName: "result4-2"
                )
            ]
        ),
        .type5: CatTypeContent(
            imageName: "type5_안락한",
            circleImageName: "c_type5_안락한",
            quote: "\"최적의 환경은 이미 준비됐는데, 오늘도 소파가 더 끌리는 당신입니다.\"",
            sections: [
                ContentSection(
                    title: "다이어트로 가는 꽃길, 걸을 일만 남았다.",
                    body: " 00님은 외부 조건만 보면 다이어트하기 가장 좋은 환경을 갖췄어요. 방해될 만한 약속 자리가 많지 않고, 오늘은 가볍게 먹자.고 함께해 주는 친구들도 있어요. 집에는 다양한 식재료가 채워져 있고, 헬스장이나 뛰기 좋은 공원도 가까운, 핑계 댈 요인이 거의 없는 완벽한 환경이에요.\n\n 다만 맛있는 음식을 특히 사랑하는 만큼, 맛없는 식단은 오래 유지하기 어렵게 느껴질 수 있어요. 그리고 땀 흘리는 과정이 조금 부담스럽게 느껴져서, 운동을 끊어 두고도 오늘은 비가 와서, 컨디션이 별로라서라는 이유로 가만히 쉬는 날이 많을 수 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 외부 조건만 보면 다이어트하기 ", style: .normal),
                        StyledRun(text: "가장 좋은 환경", style: .p500),
                        StyledRun(text: "을 갖췄어요. 방해될 만한 약속 자리가 많지 않고, \u{201C}오늘은 가볍게 먹자.\u{201D}고 ", style: .normal),
                        StyledRun(text: "함께해 주는 친구들", style: .p400),
                        StyledRun(text: "도 있어요. 집에는 다양한 식재료가 채워져 있고, 헬스장이나 뛰기 좋은 공원도 가까운, 핑계 댈 요인이 거의 없는 완벽한 환경이에요.\n\n 다만 ", style: .normal),
                        StyledRun(text: "맛있는 음식을 특히", style: .p400),
                        StyledRun(text: " 사랑하는 만큼, 맛없는 식단은 오래 유지하기 어렵게 느껴질 수 있어요. 그리고 땀 흘리는 과정이 조금 부담스럽게 느껴져서, 운동을 끊어 두고도 \u{201C}오늘은 비가 와서\u{201D}, \u{201C}컨디션이 별로라서\u{201D}라는 이유로 ", style: .normal),
                        StyledRun(text: "가만히 쉬는 날", style: .p500),
                        StyledRun(text: "이 많을 수 있어요.", style: .normal),
                    ],
                    imageName: "result5-1"
                ),
                ContentSection(
                    title: "왜 살이 안 빠질까? '좋은 음식'도 양이 중요해요",
                    body: " 00님의 주변에서 환경이 그렇게 좋은데 왜 못 빼?라고 묻지만, 다 이유가 있어요. 몸에 좋은 음식도 자주 드시는데, 마음 놓고 계속 먹다 보면 섭취량이 과해지기도 해요.이건 살 안 쪄라며, 샐러드에 소스를 넉넉히 뿌리고 후식까지 챙기는 무거운 식사가 될 수도 있어요.\n\n 또 오히려 좋은 환경에 안일해 준비하는 것만으로도 뿌듯해지기 쉬워요. 운동 등록하고, 예쁜 운동복 사고, 보조제를 챙기는 것만으로 마음이 편해질 수 있죠. 다만 실천으로 이어지지 않으면 실제 활동량은 생각보다 적을 수 있어요. 준비와 실천 사이의 간격을 조금만 줄여 보세요.",
                    bodyRuns: [
                        StyledRun(text: " 00님의 주변에서 \u{201C}환경이 그렇게 좋은데 왜 못 빼?\u{201D}라고 묻지만, 다 이유가 있어요. ", style: .normal),
                        StyledRun(text: "몸에 좋은 음식", style: .p500),
                        StyledRun(text: "도 자주 드시는데, ", style: .normal),
                        StyledRun(text: "마음 놓고 계속 먹다 보면", style: .p400),
                        StyledRun(text: " 섭취량이 과해지기도 해요.\u{201C}이건 살 안 쪄\u{201D}라며, 샐러드에 소스를 넉넉히 뿌리고 후식까지 챙기는 무거운 식사가 될 수도 있어요.\n\n 또 오히려 좋은 환경에 안일해 ", style: .normal),
                        StyledRun(text: "준비하는 것만으로도", style: .p400),
                        StyledRun(text: " 뿌듯해지기 쉬워요. 운동 등록하고, 예쁜 운동복 사고, 보조제를 챙기는 것만으로 마음이 편해질 수 있죠. 다만 실천으로 이어지지 않으면 실제 활동량은 생각보다 적을 수 있어요. ", style: .normal),
                        StyledRun(text: "준비와 실천 사이의 간격", style: .p500),
                        StyledRun(text: "을 조금만 줄여 보세요.", style: .normal),
                    ],
                    imageName: "result5-2"
                )
            ]
        ),
        .type6: CatTypeContent(
            imageName: "type6_태어난김",
            circleImageName: "c_type6_태어난김",
            quote: "\"하루 동안 쌓인 스트레스에 지쳐, 다이어트 생각은 잠시 접어 두고 싶은 당신입니다.\"",
            sections: [
                ContentSection(
                    title: "척박한 환경 속, 먹는 낙으로 버티는 생존자",
                    body: " 00님은 지금 아주 힘든 환경에서 하루하루를 버티고 있어요. 야근이 잦고, 술이나 야식을 제안하는 사람들도 많아서 마음 편히 운동할 시간도 많지 않죠. 이런 하루 속에서 지친 몸을 위로해 주는 건 맛있는 음식뿐이라고 생각해요.\n\n 스트레스를 받으면 이 정도 고생했으면 먹어도 돼하며, 자극적인 음식, 술 등 기분을 풀어줄 음식을 찾게 돼요. 먹고 나면 더 피곤해서 내일부터 다시하며 눕기도 하죠.힘든 날들은 이해하지만, 이러한 습관도 지나치게 반복되면, 몸이 점점 무겁게 느껴질 수 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 지금 ", style: .normal),
                        StyledRun(text: "아주 힘든 환경", style: .p400),
                        StyledRun(text: "에서 하루하루를 버티고 있어요. 야근이 잦고, 술이나 야식을 제안하는 사람들도 많아서 마음 편히 운동할 시간도 많지 않죠. 이런 하루 속에서 지친 몸을 위로해 주는 건 ", style: .normal),
                        StyledRun(text: "맛있는 음식뿐", style: .p500),
                        StyledRun(text: "이라고 생각해요.\n\n", style: .normal),
                        StyledRun(text: " 스트레스", style: .p500),
                        StyledRun(text: "를 받으면 \u{201C}이 정도 고생했으면 먹어도 돼\u{201D}하며, 자극적인 음식, 술 등 ", style: .normal),
                        StyledRun(text: "기분을 풀어줄", style: .p400),
                        StyledRun(text: " 음식을 찾게 돼요. 먹고 나면 더 피곤해서 \u{2018}내일부터 다시\u{2019}하며 눕기도 하죠.힘든 날들은 이해하지만, 이러한 습관도 지나치게 반복되면, 몸이 점점 무겁게 느껴질 수 있어요.", style: .normal),
                    ],
                    imageName: "result6-1"
                ),
                ContentSection(
                    title: "의지도, 환경도 막막한 '이중 장벽'의 늪",
                    body: " 00님은 게으른 게 아니라 지쳐서 잠시 놓아버린 상태에 가까워요. 다만 이 흐름이 오래 이어지면 몸과 마음이 함께 힘들어지기 쉬워요. 스트레스가 쌓이고, 음식으로 풀고, 움직이기 싫어지고, 자책이 생기고, 다시 스트레스가 쌓이는 흐름이 반복되면 이 고리를 끊을 힘조차 남아 있지 않게 될 수 있어요.\n\n 환경도 나쁘고 의지도 생기지 않을 때는 이번 생은 틀렸어라며 자포자기하기 쉬워요. 그럴수록 자책보다는 지금 지킬 수 있는 최소한의 것은 무엇일까? 생각해보세요.스트레스가 심한 날이 계속된다면 주변 사람이나 전문가의 도움을 받는 것도 좋은 방법이에요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 게으른 게 아니라 지쳐서 ", style: .normal),
                        StyledRun(text: "잠시 놓아버린 상태", style: .p500),
                        StyledRun(text: "에 가까워요. 다만 이 흐름이 오래 이어지면 몸과 마음이 함께 힘들어지기 쉬워요. 스트레스가 쌓이고, 음식으로 풀고, 움직이기 싫어지고, 자책이 생기고, 다시 ", style: .normal),
                        StyledRun(text: "스트레스가 쌓이는 흐름", style: .p400),
                        StyledRun(text: "이 반복되면 이 고리를 끊을 힘조차 남아 있지 않게 될 수 있어요.\n\n 환경도 나쁘고 의지도 생기지 않을 때는 \u{201C}이번 생은 틀렸어\u{201D}라며 ", style: .normal),
                        StyledRun(text: "자포자기", style: .p500),
                        StyledRun(text: "하기 쉬워요. 그럴수록 자책보다는 \u{201C}지금 ", style: .normal),
                        StyledRun(text: "지킬 수 있는 최소한의 것", style: .p400),
                        StyledRun(text: "은 무엇일까?\u{201D} 생각해보세요.스트레스가 심한 날이 계속된다면 주변 사람이나 전문가의 도움을 받는 것도 좋은 방법이에요.", style: .normal),
                    ],
                    imageName: "result6-2"
                )
            ]
        ),
        .type7: CatTypeContent(
            imageName: "type7_숨만",
            circleImageName: "c_type7_숨만",
            quote: "\"숨만 쉬어도 행복한 내 공간이 제일 좋은 당신, 이불 밖은 위험해!의 대명사입니다.\"",
            sections: [
                ContentSection(
                    title: "욕심 없는 평화주의자, 다이어트계의 '현상 유지' 전문",
                    body: " 00님은 평온하고 정적인 삶을 살고 계세요. 음식에도 딱히 큰 욕심이 없어서 먹는 것도 귀찮다며 끼니를 가볍게 넘기기도 하고, OTT를 보다 밥때를 놓치기도 하죠. 스트레스를 받아도 폭식하기보다는 잠을 자거나 멍하니 쉬는 편이에요.\n\n 또, 집을 가장 편안한 공간으로 느끼고 있어요. 좋아하는 향초, 푹신한 쿠션, 재미있는 OTT 구독까지 갖춰져 있어서, 굳이 밖에 나가지 않아도 집 안에서 행복을 충분히 누릴 수 있어요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 ", style: .normal),
                        StyledRun(text: "평온하고 정적인 삶", style: .p500),
                        StyledRun(text: "을 살고 계세요. 음식에도 딱히 큰 욕심이 없어서 \u{201C}먹는 것도 귀찮다\u{201D}며 끼니를 가볍게 넘기기도 하고, OTT를 보다 밥때를 놓치기도 하죠. 스트레스를 받아도 폭식하기보다는 잠을 자거나 ", style: .normal),
                        StyledRun(text: "멍하니 쉬는 편", style: .p400),
                        StyledRun(text: "이에요.\n\n 또, ", style: .normal),
                        StyledRun(text: "집", style: .p500),
                        StyledRun(text: "을 가장 편안한 공간으로 느끼고 있어요. 좋아하는 향초, 푹신한 쿠션, 재미있는 OTT 구독까지 갖춰져 있어서, ", style: .normal),
                        StyledRun(text: "굳이 밖에 나가지 않아도", style: .p400),
                        StyledRun(text: " 집 안에서 행복을 충분히 누릴 수 있어요.", style: .normal),
                    ],
                    imageName: "result7-1"
                ),
                ContentSection(
                    title: "평화로워 보이지만, 조용히 버티고 있는 몸",
                    body: " 00님은 나는 많이 안 먹으니까 살 안 쪄라고 안심하고 계실 수도 있어요. 체중계 숫자는 그대로일 수 있지만, 몸이 건강한 상태라는 뜻은 아닐 수 있어요. 움직임이 적고 식사도 부족하면 근육이 줄고 체력이 떨어지는 방향으로 흐를 수 있어요. 팔다리는 가늘어도 탄력이 떨어지거나 쉽게 피로해지는 느낌이 들 수도 있죠.\n\n 움직임이 적으면 기초대사량도 떨어지기 쉬워요. 지금은 괜찮아 보여도, 나중에 식사량이 조금만 늘어나도 고무줄 체질이 될 수 있어요. 또 집에 가만히 있으면 갈증을 덜 느껴 물을 적게 마시기 쉬운데, 이것도 피로와 피부 컨디션에 영향을 줄 수 있어요. 큰 운동이 아니더라도 몸을 조금씩 쓰는 습관을 가져보세요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 \u{201C}나는 많이 안 먹으니까 살 안 쪄\u{201D}라고 안심하고 계실 수도 있어요. 체중계 숫자는 그대로일 수 있지만, 몸이 건강한 상태라는 뜻은 아닐 수 있어요. 움직임이 적고 식사도 부족하면 ", style: .normal),
                        StyledRun(text: "근육이 줄고 체력이 떨어지는", style: .p500),
                        StyledRun(text: " 방향으로 흐를 수 있어요. 팔다리는 가늘어도 탄력이 떨어지거나 ", style: .normal),
                        StyledRun(text: "쉽게 피로", style: .p400),
                        StyledRun(text: "해지는 느낌이 들 수도 있죠.\n\n 움직임이 적으면 ", style: .normal),
                        StyledRun(text: "기초대사량", style: .p500),
                        StyledRun(text: "도 떨어지기 쉬워요. 지금은 괜찮아 보여도, 나중에 식사량이 조금만 늘어나도 고무줄 체질이 될 수 있어요. 또 집에 가만히 있으면 갈증을 덜 느껴 물을 적게 마시기 쉬운데, 이것도 피로와 피부 컨디션에 영향을 줄 수 있어요. 큰 운동이 아니더라도 ", style: .normal),
                        StyledRun(text: "몸을 조금씩 쓰는 습관", style: .p400),
                        StyledRun(text: "을 가져보세요.", style: .normal),
                    ],
                    imageName: "result7-2"
                )
            ]
        ),
        .type8: CatTypeContent(
            imageName: "type8_매일이",
            circleImageName: "c_type8_매일이",
            quote: "\"불필요한 움직임은 사치인 당신. 효율을 위해 '초절전 생존 모드'로 작동 중입니다.\"",
            sections: [
                ContentSection(
                    title: "치열한 두뇌 노동과 효율 중심의 삶",
                    body: " 00님은 게으른 것과는 거리가 멀고, 누구보다 치열하게 머리를 쓰고 있어요.하루 종일 업무나 학업으로 머리가 풀가동 중이라, 몸을 움직일 에너지는 최소한으로 아끼며 하루를 버티고 있는 상태에 가까워요.\n\n 그래서 자리에서 일어나 움직이는 것조차 비효율처럼 느껴지고, 모든 걸 손 닿는 곳에 두고 일에 집중하게 되죠. 정적인 모습은 게으름이 아니라, 에너지를 방전시키지 않으려는 나만의 생존 방식이에요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 게으른 것과는 거리가 멀고, 누구보다 치열하게 머리를 쓰고 있어요.하루 종일 업무나 학업으로 머리가 풀가동 중이라, 몸을 움직일 에너지는 ", style: .normal),
                        StyledRun(text: "최소한으로 아끼며", style: .p400),
                        StyledRun(text: "하루를 버티고 있는 상태", style: .p500),
                        StyledRun(text: "에 가까워요.\n\n 그래서 자리에서 일어나 움직이는 것조차 ", style: .normal),
                        StyledRun(text: "비효율", style: .p400),
                        StyledRun(text: "처럼 느껴지고, 모든 걸 손 닿는 곳에 두고 일에 집중하게 되죠. 정적인 모습은 게으름이 아니라, 에너지를 방전시키지 않으려는 ", style: .normal),
                        StyledRun(text: "나만의 생존 방식", style: .p500),
                        StyledRun(text: "이에요.", style: .normal),
                    ],
                    imageName: "result8-1"
                ),
                ContentSection(
                    title: "굶다가 때우는 악순환, '연료 주입식 식사'",
                    body: " 00님은 배고픔이나 음식이 필요하다는 신호를 놓치는 경우가 많아요. 먹는 시간도 아깝다며 끼니를 거르거나 배고픔을 커피나 음료로 달래는 일이 잦고, 배가 많이 고파진 뒤에야 편의점 음식을 급하게 찾아 먹게 되기도 해요.\n\n 식사를 쉬는 시간이 아니라 급하게 충전하는 시간으로 여기게 되면, 몸이 식사를 불규칙하게 받아들여요.거르거나 한꺼번에 많이 먹는 패턴이 반복되면 피로와 집중력 저하가 함께 찾아오기 쉬워요. 바쁜 와중에 식사 시간을 일정처럼 고정해보는 연습도 필요해요.",
                    bodyRuns: [
                        StyledRun(text: " 00님은 배고픔이나 음식이 필요하다는 신호를 놓치는 경우가 많아요. \u{201C}먹는 시간도 아깝다\u{201D}며 ", style: .normal),
                        StyledRun(text: "끼니를 거르거나", style: .p400),
                        StyledRun(text: " 배고픔을 커피나 음료로 달래는 일이 잦고, 배가 많이 고파진 뒤에야 ", style: .normal),
                        StyledRun(text: "편의점 음식", style: .p500),
                        StyledRun(text: "을 급하게 찾아 먹게 되기도 해요.\n\n 식사를 쉬는 시간이 아니라 ", style: .normal),
                        StyledRun(text: "급하게 충전", style: .p500),
                        StyledRun(text: "하는 시간으로 여기게 되면, 몸이 식사를 불규칙하게 받아들여요. 거르거나 한꺼번에 많이 먹는 패턴이 반복되면 피로와 집중력 저하가 함께 찾아오기 쉬워요. 바쁜 와중에 ", style: .normal),
                        StyledRun(text: "식사 시간을 일정처럼 고정", style: .p400),
                        StyledRun(text: "해보는 연습도 필요해요.", style: .normal),
                    ],
                    imageName: "result8-2"
                )
            ]
        )
    ]

    static func content(for type: CatType) -> CatTypeContent {
        contents[type] ?? contents[.type1]!
    }
}
