import SwiftUI
import Lottie
import WidgetKit

struct RutineView: View {
    @Environment(\.scenePhase) private var scenePhase

    var isTabActive: Bool = true

    // 오늘의 습관 카드 3개 (운동/식욕/환경, 매일 새로 선택)
    @State private var habits: [Habit] = HabitRepository.todaysHabits()

    @State private var currentIndex: Int? = 0
    @State private var flipped: [Bool] = [false, false, false]
    @State private var completed: [Bool] = [false, false, false]

    // 하루 3개를 모두 완료한 순간 컨페티를 하루에 한 번만 재생
    @AppStorage("confettiShownDate") private var confettiShownDate: String = ""
    @State private var showConfetti = false

    // 카드 상태를 날짜별로 유지 (날짜가 바뀌면 리셋, 앱을 껐다 켜도 오늘 상태 유지)
    @AppStorage("dailyCardStateDate") private var cardStateDate: String = ""
    @AppStorage("dailyFlipped") private var flippedRaw: String = "0,0,0"
    @AppStorage("dailyCompleted") private var completedRaw: String = "0,0,0"
    // 오늘 카드별 별 지급 여부 (한 번 지급되면 되돌리기/재완료 시에도 추가 지급 안 함)
    @AppStorage("dailyStarAwarded") private var starAwardedRaw: String = "0,0,0"

    @AppStorage("hasSeenRutineOnboarding") private var hasSeenRutineOnboarding: Bool = false
    @State private var showOnboarding = false

    private static let cardWidth: CGFloat = 300
    private static let cardHeight: CGFloat = 490
    private static let cardSpacing: CGFloat = 20

    var body: some View {
        VStack(spacing: 0) {
            Text("오늘의 다이어트 습관")
                .font(.F_Navigation)
                .foregroundColor(Color("BK"))
                .padding(.top, 12)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    Button {
                        showOnboarding = true
                    } label: {
                        Image("ic_?pink")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 34, height: 34)
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 12)
                }

            Text("진행할 습관 카드를 선택해 확인해 주세요")
                .font(.F_Bodymedium)
                .foregroundColor(Color("BK"))
                .padding(.top, 32)

            habitIconRow
                .padding(.top, 20)

            habitCardPager
                .padding(.top, 20)

            // Button("로띠 테스트") {
            //     showConfetti = true
            // }
            // .padding(.bottom, 16)

            Spacer(minLength: 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("P050"))
        .onAppear { refreshForToday() }
        // 자정이 지난 뒤 앱을 다시 열었을 때도 새 카드로 교체
        .onChange(of: scenePhase) {
            if scenePhase == .active { refreshForToday() }
        }
        .onChange(of: isTabActive) { _, isActive in
            if isActive && !hasSeenRutineOnboarding {
                showOnboarding = true
            }
        }
        .onChange(of: flipped) {
            flippedRaw = HabitProgressStore.encodeFlags(flipped)
            if flipped.allSatisfy({ $0 }) {
                NotificationScheduler.cancelDailyReminder()
            }
            syncWidget()
        }
        .onChange(of: completed) {
            completedRaw = HabitProgressStore.encodeFlags(completed)
            celebrateIfAllCompleted()
            syncWidget()
        }
        .overlay {
            if showOnboarding {
                RutineOnboardingView {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showOnboarding = false
                    }
                    hasSeenRutineOnboarding = true
                }
                .transition(.opacity)
            }
        }
        .overlay {
            if showConfetti {
                ZStack{
                    Color.black
                        .opacity(0.6)
                        .ignoresSafeArea()
                    LottieView(animation: .named("goal_cat_v2"))
                        .playing(loopMode: .playOnce)
                        .resizable()
                        .animationDidFinish { _ in
                            showConfetti = false
                        }
                        .aspectRatio(3.0 / 2.0, contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .scaleEffect(1.5)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    // 오늘의 습관 3개를 모두 완료한 순간 컨페티 재생 (앱 재실행 시 중복 재생 방지)
    private func celebrateIfAllCompleted() {
        guard completed.allSatisfy({ $0 }),
              confettiShownDate != HabitProgressStore.todayID() else { return }
        confettiShownDate = HabitProgressStore.todayID()
        showConfetti = true
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    // 날짜가 바뀌었으면 오늘의 새 카드로 교체하고 상태 리셋, 같은 날이면 저장된 상태 복원
    private func refreshForToday() {
        let today = HabitProgressStore.todayID()
        if cardStateDate != today {
            cardStateDate = today
            flippedRaw = "0,0,0"
            completedRaw = "0,0,0"
            starAwardedRaw = "0,0,0"
            habits = HabitRepository.todaysHabits()
            currentIndex = 0
        }
        flipped = HabitProgressStore.parseFlags(flippedRaw)
        completed = HabitProgressStore.parseFlags(completedRaw)

        // 오늘의 습관 알림 스케줄 (완료한 습관과 "먹지 않음" 끼니의 알림은 제외)
        NotificationScheduler.requestAuthorization()
        let completedCodes = Set(zip(habits, completed).filter(\.1).map(\.0.code))
        NotificationScheduler.scheduleToday(codes: habits.map(\.code), completedCodes: completedCodes)
        // 매일 오전 9시 알림: 카드를 아직 다 열지 않았으면 등록, 다 열었으면 등록하지 않음
        if !flipped.allSatisfy({ $0 }) {
            NotificationScheduler.scheduleDailyReminder()
        }

        syncWidget()
    }

    private func syncWidget() {
        syncWidgetData(habits: habits, completed: completed, flipped: flipped)
    }

    // MARK: - 습관 아이콘 (현재 카드에 따라 색상 변경)

    private var habitIconRow: some View {
        HStack(spacing: 12) {
            ForEach(habits) { habit in
                Image(habit.iconName)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .foregroundColor(habit.id == (currentIndex ?? 0) ? Color("P400") : Color("G200"))
                    .animation(.easeInOut(duration: 0.2), value: currentIndex)
            }
        }
    }

    // MARK: - 습관 카드 페이저

    private var habitCardPager: some View {
        GeometryReader { geometry in
            ScrollView(.horizontal) {
                HStack(spacing: Self.cardSpacing) {
                    ForEach(habits) { habit in
                        HabitCardView(
                            habit: habit,
                            isFlipped: $flipped[habit.id],
                            isCompleted: $completed[habit.id]
                        )
                        .frame(width: Self.cardWidth, height: Self.cardHeight)
                        .id(habit.id)
                    }
                }
                .scrollTargetLayout()
            }
            // 카드가 항상 가운데 오도록 좌우 여백 지정
            .contentMargins(.horizontal, (geometry.size.width - Self.cardWidth) / 2, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $currentIndex)
            .scrollIndicators(.hidden)
        }
        .frame(height: Self.cardHeight)
    }
}

// MARK: - 습관 카드 (탭하면 뒤집히는 카드)

struct HabitCardView: View {
    let habit: Habit
    @Binding var isFlipped: Bool
    @Binding var isCompleted: Bool

    // 습관 완료 1개당 별 1개 적립 (HomeView와 같은 키)
    @AppStorage("starCount") private var starCount: Int = 0
    // 오늘 이 카드에 대해 별을 이미 지급했는지 여부
    @AppStorage("dailyStarAwarded") private var starAwardedRaw: String = "0,0,0"

    // 이번 주 습관 달성률: 완료 개수 / 21 (하루 3개 * 7일), HomeView와 같은 키
    @AppStorage("weeklyProgress") private var weeklyProgress: Double = 0
    @AppStorage("weeklyCompletedCount") private var weeklyCompletedCount: Int = 0
    // 요일별 완료 개수 (일~토, 하루 최대 3개)
    @AppStorage("dailyCompletedCounts") private var dailyCountsRaw: String = "0,0,0,0,0,0,0"
    // 주가 바뀌면 기록을 리셋하기 위한 주 식별자 (예: "2026-30")
    @AppStorage("weeklyProgressWeekID") private var weekID: String = ""

    private static let cornerRadius: CGFloat = 45

    var body: some View {
        ZStack {
            // 앞면: 습관 이미지
            cardFront
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(isFlipped ? 0 : 180), axis: (x: 0, y: 1, z: 0))

            // 뒷면: 카드 뒷면 이미지
            cardBack
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? -180 : 0), axis: (x: 0, y: 1, z: 0))
        }
        .onTapGesture {
            // 이미 깐 카드는 다시 뒤집히지 않음
            guard !isFlipped else { return }
            withAnimation(.easeInOut(duration: 0.6)) {
                isFlipped = true
            }
        }
    }

    private var cardFront: some View {
        VStack(spacing: 0) {
            Image(habit.iconName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundColor(Color("P400"))
                .padding(.top, 16)

            Text(habit.text)
                .font(.F_Bodyoption)
                .foregroundColor(Color("BK"))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 12)
                .padding(.top, 16)

            habitImage
                .overlay(alignment: .bottomTrailing) {
                    if isCompleted {
                        Image("rutine_done")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120)
                    }
                }
            if isCompleted {
                revertButton
                    .padding(.top, 12)
                    .padding(.bottom,20)
            } else {
                completeButton
                    .padding(.top, 12)
                    .padding(.bottom,20)
            }
        }
        .frame(maxWidth: 300, maxHeight: 490)
        .background(Color("W"))
        .cornerRadius(Self.cornerRadius)
    }

    private var habitImage: some View {
        Image(habit.imageName)
            .resizable()
            .scaledToFit()
            .frame(width: 260, height: 260)
            .opacity(isCompleted ? 0.2 : 1)
    }

    private var revertButton: some View {
        Button("되돌리기") {
            withAnimation(.spring(duration: 0.4)) {
                isCompleted = false
            }
            revertWeeklyProgress()
            HabitStore.removeLog(code: habit.code, dateID: HabitProgressStore.todayID())
        }
        .font(.F_Bodyregular)
        .foregroundColor(Color("G300"))
        .frame(height: 48)
    }

    private var completeButton: some View {
        AppButton(
            title: "완료했나요?",
            style: .pink,
            size: .medium
        ) {
            withAnimation(.spring(duration: 0.4)) {
                isCompleted = true
            }
            var awarded = HabitProgressStore.parseFlags(starAwardedRaw)
            if !awarded[habit.id] {
                starCount += 1
                awarded[habit.id] = true
                starAwardedRaw = HabitProgressStore.encodeFlags(awarded)
            }
            updateWeeklyProgress()
            // completion_logs에 완료 기록 (주차 전환 시 난이도 재계산의 근거)
            HabitStore.log(code: habit.code, dateID: HabitProgressStore.todayID(), status: .completed)
            // 달성했으니 오늘 남은 알림 취소 (식사 연동 습관의 끼니별 반복 알림 중단)
            NotificationScheduler.cancelNotifications(code: habit.code)
        }
        .disabled(isCompleted)
    }

    private func revertWeeklyProgress() {
        weeklyCompletedCount = max(0, weeklyCompletedCount - 1)
        weeklyProgress = Double(weeklyCompletedCount) / Double(HabitProgressStore.cardsPerWeek)

        var dailyCounts = HabitProgressStore.parseDailyCounts(dailyCountsRaw)
        let today = HabitProgressStore.todayIndex()
        dailyCounts[today] = max(0, dailyCounts[today] - 1)
        dailyCountsRaw = HabitProgressStore.encodeDailyCounts(dailyCounts)
    }

    // 이번 주 완료 개수를 1 올리고 주간/요일별 달성률 갱신 (주가 바뀌었으면 0부터 다시 시작)
    private func updateWeeklyProgress() {
        let currentWeekID = HabitProgressStore.currentWeekID()
        if weekID != currentWeekID {
            weekID = currentWeekID
            weeklyCompletedCount = 0
            dailyCountsRaw = HabitProgressStore.encodeDailyCounts(Array(repeating: 0, count: 7))
        }
        weeklyCompletedCount = min(weeklyCompletedCount + 1, HabitProgressStore.cardsPerWeek)
        weeklyProgress = Double(weeklyCompletedCount) / Double(HabitProgressStore.cardsPerWeek)

        var dailyCounts = HabitProgressStore.parseDailyCounts(dailyCountsRaw)
        let today = HabitProgressStore.todayIndex()
        dailyCounts[today] = min(dailyCounts[today] + 1, HabitProgressStore.cardsPerDay)
        dailyCountsRaw = HabitProgressStore.encodeDailyCounts(dailyCounts)
    }

    // 앞면과 동일하게 컨테이너 크기를 그대로 채움
    private var cardBack: some View {
        Color.clear
            .overlay(
                Image("card_back")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 300,height: 490)
                    .clipped()
            )
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
    }
}

#Preview {
    RutineView()
}

#Preview("카드 앞면") {
    HabitCardView(
        habit: HabitRepository.todaysHabits()[0],
        isFlipped: .constant(true),
        isCompleted: .constant(false)
    )
    .frame(width: 300, height: 490)
}

// 문구가 가장 긴 습관(D24)으로 잘림 여부 확인용
#Preview("카드 앞면 (긴 문구)") {
    let record = HabitDatabase.habit(code: "D24")!
    HabitCardView(
        habit: Habit(id: 0,
                     code: record.code,
                     title: record.category.title,
                     iconName: record.category.iconName,
                     text: record.text,
                     imageName: record.imageName),
        isFlipped: .constant(true),
        isCompleted: .constant(false)
    )
    .frame(width: 300, height: 490)
}
