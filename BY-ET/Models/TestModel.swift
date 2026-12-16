import Foundation

/// 선택지 하나
struct QuestionOption: Identifiable, Codable, Hashable {
    let id: String
    let text: String
    let value: String
    let score: Int   // A=1점, B=0점
}

/// 기준 카테고리 (운동 / 식욕 / 환경)
enum QuestionCategory: String, Codable, CaseIterable {
    case exercise = "운동"
    case appetite = "식욕"
    case environment = "환경"
}

struct Question: Identifiable, Codable {
    let id: String
    let order: Int
    let title: String
    let category: QuestionCategory
    let options: [QuestionOption]
}

struct UserAnswer: Codable, Identifiable {
    var id: String { questionId }
    let questionId: String
    let category: QuestionCategory
    let selectedOption: QuestionOption
}

struct QuestionRepository {
    static let questions: [Question] = [
        // 기준 1: 운동 (Q1~Q5)
        Question(id: "Q1", order: 1,
            title: "오랜만에 찾아온 휴일,\n당신의 모습과 더 가까운 것은?",
            category: .exercise,
            options: [
                QuestionOption(id: "Q1_A", text: "운동이나 산책을 하거나, 약속에 나간다.", value: "active", score: 1),
                QuestionOption(id: "Q1_B", text: "침대에서 드라마를 보거나,\n 늦잠을 자며 푹 쉰다.", value: "rest", score: 0)
            ]
        ),
        Question(id: "Q2", order: 2,
            title: "건물 2층에 올라가야 할 때\n나의 선택은?",
            category: .exercise,
            options: [
                QuestionOption(id: "Q2_A", text: "건강을 생각해 웬만하면 계단을 이용한다.", value: "stairs", score: 1),
                QuestionOption(id: "Q2_B", text: "무조건 엘리베이터를 기다린다.", value: "elevator", score: 0)
            ]
        ),
        Question(id: "Q3", order: 3,
            title: "10분 정도 걸어가야 하는\n가까운 거리라면?",
            category: .exercise,
            options: [
                QuestionOption(id: "Q3_A", text: "음악이나 팟캐스트를 들으며 걷는다.", value: "walk", score: 1),
                QuestionOption(id: "Q3_B", text: "버스나 택시를 먼저 생각한다.", value: "ride", score: 0)
            ]
        ),
        Question(id: "Q4", order: 4,
            title: "집에서 혼자 식사를 마친 직후,\n나의 모습은?",
            category: .exercise,
            options: [
                QuestionOption(id: "Q4_A", text: "바로 설거지와 뒷정리를 한다.", value: "immediate", score: 1),
                QuestionOption(id: "Q4_B", text: "좀 쉬었다가 나중에 한다.", value: "delayed", score: 0)
            ]
        ),
        Question(id: "Q5", order: 5,
            title: "새로운 모임에 들어갔다.\n선택한 모임의 특성은?",
            category: .exercise,
            options: [
                QuestionOption(id: "Q5_A", text: "몸을 움직이거나 밖에 나가는 활동 중심\n(운동, 산책, 댄스 등)", value: "active_group", score: 1),
                QuestionOption(id: "Q5_B", text: "앉아서 하는 정적인 활동 및 대화 중심\n(독서, 공부, 술자리 등)", value: "static_group", score: 0)
            ]
        ),

        // 기준 2: 식욕 (Q6~Q10)
        Question(id: "Q6", order: 6,
            title: "스트레스를 받는 상황에서\n나의 행동은?",
            category: .appetite,
            options: [
                QuestionOption(id: "Q6_A", text: "평소보다 자꾸 먹을 것이 당기거나, 자극적인 음식을 찾게 된다.", value: "stress_eat", score: 1),
                QuestionOption(id: "Q6_B", text: "입맛이 없어지거나, 식사를 거르게 되는 경우가 많다.", value: "stress_skip", score: 0)
            ]
        ),
        Question(id: "Q7", order: 7,
            title: "배가 부를 때,\n맛있는 음식이 눈앞에 있다면?",
            category: .appetite,
            options: [
                QuestionOption(id: "Q7_A", text: "일단 한입이라도 더 먹는 편이다.", value: "overeat", score: 1),
                QuestionOption(id: "Q7_B", text: "바로 숟가락을 내려놓는다.", value: "stop", score: 0)
            ]
        ),
        Question(id: "Q8", order: 8,
            title: "친구와의 저녁 약속에서 맛있는 치킨\n한 조각이 남았다. 나의 선택은?",
            category: .appetite,
            options: [
                QuestionOption(id: "Q8_A", text: "\"혹시... 이거 내가 먹어도 돼?\"하고 물어보고 먹는다.", value: "ask_eat", score: 1),
                QuestionOption(id: "Q8_B", text: "\"이거 하나 누가 먹어라~\"하고 양보한다.", value: "yield", score: 0)
            ]
        ),
        Question(id: "Q9", order: 9,
            title: "식사를 배부르게 마친 직후,\n나의 다음 행동은?",
            category: .appetite,
            options: [
                QuestionOption(id: "Q9_A", text: "식후에 디저트나 간식을 찾게 되는 편이다.", value: "dessert", score: 1),
                QuestionOption(id: "Q9_B", text: "식후에는 물이나 차 정도로 입을 헹구면 충분하다.", value: "tea_water", score: 0)
            ]
        ),
        Question(id: "Q10", order: 10,
            title: "지인과 술집에 갔을 때, 나의 행동은?",
            category: .appetite,
            options: [
                QuestionOption(id: "Q10_A", text: "나오는 안주를 많이든 적게든 계속 집어 먹는다.", value: "eat_all", score: 1),
                QuestionOption(id: "Q10_B", text: "안주가 딱히 땡기지 않아 거의 손대지 않는다.", value: "not_tempted", score: 0)
            ]
        ),

        // 기준 3: 환경 (Q11~Q15)
        Question(id: "Q11", order: 11,
            title: "약속이나 회식에서 \"나 요즘 다이어트 중이야\"라고 말한다면, 주위의 반응은?",
            category: .environment,
            options: [
                QuestionOption(id: "Q11_A", text: "상황을 이해하고 배려해주는 편일 것 같다.", value: "supportive", score: 1),
                QuestionOption(id: "Q11_B", text: "그럼에도 각종 안주와 술을 권하는 분위기일 것 같다.", value: "unsupportive", score: 0)
            ]
        ),
        Question(id: "Q12", order: 12,
            title: "집 냉장고나 선반을 떠올렸을 때, 더 가까운 모습은?",
            category: .environment,
            options: [
                QuestionOption(id: "Q12_A", text: "먹을 게 딱히 없거나, 있어도 과일, 견과류 등 건강한 간식 위주로 있는 편이다. ", value: "healthy_stock", score: 1),
                QuestionOption(id: "Q12_B", text: "냉동식품, 과자, 라면 등 먹고 싶은 간식이 자주 쌓여 있는 편이다.", value: "junk_stock", score: 0)
            ]
        ),
        Question(id: "Q13", order: 13,
            title: "하루 일과(일·학교·집안일 등)를 마친 저녁, 나의 모습은?",
            category: .environment,
            options: [
                QuestionOption(id: "Q13_A", text: "운동이나 집밥 등 나만의 루틴을 챙기는 편이다.", value: "routine", score: 1),
                QuestionOption(id: "Q13_B", text: "피곤해서 배달이나 간편식으로 대충 때우거나 끼니를 거르고 쉬는 편이다.", value: "exhausted", score: 0)
            ]
        ),
        Question(id: "Q14", order: 14,
            title: "같이 사는 사람이나 자주 함께 밥 먹는 사람과 있을 때, 나의 식사는?",
            category: .environment,
            options: [
                QuestionOption(id: "Q14_A", text: "별 영향이 없거나, 오히려 더 잘 챙겨 먹게 된다.", value: "regular_household", score: 1),
                QuestionOption(id: "Q14_B", text: "배달, 간식, 야식처럼 평소보다 더 먹게 되는 편이다.", value: "delivery_household", score: 0)
            ]
        ),
        Question(id: "Q15", order: 15,
            title: "주변 사람과 야근, 시험공부 등 밤 늦게까지 남게 됐을 때, 주변 분위기는?",
            category: .environment,
            options: [
                QuestionOption(id: "Q15_A", text: "\"얼른 끝내고 가자.\" 각자 조용히 마무리하는 분위기다.", value: "quiet_finish", score: 1),
                QuestionOption(id: "Q15_B", text: "\"출출하지?\" 누군가 군것질이나 야식을 제안하는 분위기다.", value: "suggest_snack", score: 0)
            ]
        )
    ]
}
