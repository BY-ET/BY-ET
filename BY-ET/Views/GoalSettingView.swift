import SwiftUI

struct GoalSettingView: View {
    @StateObject private var viewModel: GoalSettingViewModel
    let onClose: () -> Void
    var catType: CatType = .type1
    var onStart: () -> Void = {}

    @State private var timeEditing: TimeEditing?
    @State private var isSettingEnvironment = false
    @State private var showStepInfo = false
    @AppStorage("nickname") private var nickname: String = ""

    init(onClose: @escaping () -> Void,
         catType: CatType = .type1,
         onStart: @escaping () -> Void = {},
         startStep: Int = 1) {
        self.onClose = onClose
        self.catType = catType
        self.onStart = onStart
        _viewModel = StateObject(wrappedValue: GoalSettingViewModel(startStep: startStep))
    }

    var body: some View {
        ZStack(alignment: .top){
            VStack(spacing: 0) {
                ZStack{
                    Text("\(nickname)님의 목표 설정")
                        .font(.F_Navigation)
                        .foregroundColor(Color("BK"))
                    HStack (spacing: 0){
                        Button {
                            if viewModel.isFirstStep {
                                onClose()
                            } else {
                                withAnimation { viewModel.goToPreviousStep() }
                            }
                        } label: {
                            Image(viewModel.isFirstStep ? "ic_close" : "ic_arrow_left")
                                .renderingMode(.template)
                                .foregroundColor(Color("G500"))
                        }
                        Spacer()
                    }
                }.padding(.bottom, 20)
                    .padding(.horizontal, 20)
                
                SegmentedProgressBar(totalSteps: viewModel.totalSteps, currentStep: viewModel.step)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 38)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("설정 \(viewModel.step).")
                        .font(.F_Headline)
                        .foregroundColor(Color("P400"))
                    HStack(spacing: 8) {
                        Text(viewModel.questionTitle)
                            .font(.F_Headline)
                            .foregroundStyle(Color("BK"))
                            .multilineTextAlignment(.leading)
                        if viewModel.step >= 3 {
                            Button {
                                showStepInfo.toggle()
                            } label: {
                                Image("ic_?blue")
                            }
                        }
                        Spacer()
                    }
                    if let subtitle = stepSubtitle {
                        Text(subtitle)
                            .font(.F_footnoteregular)
                            .foregroundColor(Color("G500"))
                            .multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .zIndex(1)

                VStack(spacing: 0){
                    Spacer()
                    stepContent
                    Spacer()
                }
                .padding(.bottom, 80)
            }
            VStack(spacing: 0){
                if showStepInfo, let qa = stepInfoQA {
                    stepInfoTooltip(qa: qa)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 194)
                }
            }
            
            VStack(spacing: 0){
                Spacer()
                // 다음 버튼
                AppButton(title: viewModel.isLastStep ? "완료" : (viewModel.step == 3 ? "확인" : "다음"),
                          style: viewModel.isNextEnabled ? .pink : .graysoft,
                          size: .large) {
                    if viewModel.isLastStep {
                        // 유형+목표+기간+시간 프로필 저장 (매칭 엔진이 이 프로필로 습관 선택)
                        HabitStore.saveProfile(viewModel.makeProfile(catType: catType))
                        isSettingEnvironment = true
                    } else {
                        withAnimation { viewModel.goToNextStep() }
                    }
                }
                .disabled(!viewModel.isNextEnabled)
                .padding(.bottom, 20)
            }
        }
        
        .background(Color("P050"))
        .animation(.easeInOut, value: viewModel.step)
        .onChange(of: viewModel.step) { _, _ in
            showStepInfo = false
        }
        .sheet(item: $timeEditing) { editing in
            TimeWheelSheet(
                title: editing.title,
                time: editing.initialTime,
                onDone: editing.onSave
            )
        }
        .fullScreenCover(isPresented: $isSettingEnvironment) {
            GoalSetting_LoadingView(catType: catType, onStart: onStart)
        }
    }

    private func stepInfoTooltip(qa: (question: String, answer: String)) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(qa.question)
                .font(.F_Bodymedium)
                .foregroundColor(Color("B300"))
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 310, alignment: .leading)
            Text(qa.answer)
                .font(.F_Bodyregular)
                .foregroundColor(Color("G500"))
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 310, alignment: .leading)
        }
        .padding(20)
        .background(Color("W"))
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 32,
                bottomTrailingRadius: 0,
                topTrailingRadius: 32
            )
        )
        .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 1)
    }

    private var stepInfoQA: (question: String, answer: String)? {
        switch viewModel.step {
        case 3:
            return (
                question: "Q. 식사시간이 불규칙하면 어떻게 하나요?",
                answer: "A. 식사 영역에 해당하는 미션 알림을 받길 희망하는 시간으로 입력해 주세요!"
            )
        case 4:
            return (
                question: "Q. 외출, 귀가가 너무 불규칙하거나 집에 있는 경우가 많을 경우에는 어떻게 하나요?",
                answer: "A. 꼭 집 밖을 나가지 않더라도 주로 움직이게 되는 시간과 활동을 마무리하는 시간 기준 혹은 운동/환경 영역에서의 미션 알림을 받고 싶은 시간으로 입력해 주세요!"
            )
        default:
            return nil
        }
    }

    private var stepSubtitle: String? {
        switch viewModel.step {
        case 2:
            return "해당 기간동안 (\(viewModel.selectedHabit ?? "")) 습관에 도달할 수 있는 미션 위주로 받아볼 수 있어요!"
        case 3:
            return "해당 식사 시간에 미션 알림을 드릴 예정이에요."
        case 4:
            return "해당 외출, 귀가 시간에 미션 알림을 드릴 예정이에요."
        default:
            return nil
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch viewModel.step {
        case 1:
            optionList(options: viewModel.habitOptions, selected: viewModel.selectedHabit) {
                viewModel.selectHabit($0)
            }
        case 2:
            optionList(options: viewModel.periodOptions, selected: viewModel.selectedPeriod) {
                viewModel.selectPeriod($0)
            }
        case 3:
            mealTimeContent
        default:
            outingTimeContent
        }
    }

    // 설정1, 설정2 공용 선택지 버튼 목록
    private func optionList(options: [String], selected: String?, onSelect: @escaping (String) -> Void) -> some View {
        VStack(spacing: 8) {
            ForEach(options, id: \.self) { option in
                AppButton(title: option,
                          style: selected == option ? .questionSelected : .question,
                          size: .question) {
                    onSelect(option)
                }
            }
        }
    }

    // 설정3: 식사시간
    private var mealTimeContent: some View {
        VStack(spacing: 0){
            HStack {
                Spacer()
                Text("먹지 않음")
                    .font(.F_footnotemedium)
                    .foregroundColor(Color("G500"))
            }.padding(.bottom, 12)
            
            VStack(spacing: 32) {
                ForEach(viewModel.meals) { meal in
                    HStack(spacing: 12) {
                        Text(meal.name)
                            .font(.F_Bodyoption)

                        AppButton(title: meal.isSkipped ? "먹지 않음" : viewModel.timeText(meal.time),
                                  style: .question,
                                  size: .time) {
                            timeEditing = TimeEditing(
                                title: "\(meal.name) 식사시간 설정",
                                initialTime: meal.time,
                                onSave: { viewModel.updateMealTime(id: meal.id, time: $0) }
                            )
                        }
                        .disabled(meal.isSkipped)

                        Button {
                            viewModel.toggleMealSkipped(id: meal.id)
                        } label: {
                            Image("ic_select")
                                .renderingMode(.template)
                                .foregroundColor(meal.isSkipped ? Color("P400") : Color("G200"))
                                .background(Color("P050"))
                                .clipShape(Circle())
                        }
                    }
                }
            }
        }.padding(.horizontal, 20)
    }

    // 설정4: 외출시간 (평일/주말 섹션 아래 외출/귀가 시간)
    private var outingTimeContent: some View {
        VStack(spacing: 16) {
            ForEach(viewModel.outings) { outing in
                outingSection(outing: outing)
            }
        }
    }

    private func outingSection(outing: OutingTime) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(outing.label)
                .font(.F_Bodyoption)
                .foregroundColor(Color("G400"))

            outingRow(outing: outing, title: "외출", keyPath: \.departure)
            outingRow(outing: outing, title: "귀가", keyPath: \.arrival)
        }
        .padding(20)
    }

    private func outingRow(outing: OutingTime, title: String, keyPath: WritableKeyPath<OutingTime, Date>) -> some View {
        HStack {
            Text(title)
                .font(.F_Bodyoption)
                .foregroundColor(Color("BK"))
            Spacer()
            Button {
                timeEditing = TimeEditing(
                    title: "\(outing.label) \(title) 시간",
                    initialTime: outing[keyPath: keyPath],
                    onSave: { viewModel.updateOutingTime(id: outing.id, keyPath: keyPath, time: $0) }
                )
            } label: {
                Text(viewModel.timeText(outing[keyPath: keyPath]))
                    .font(.F_Bodyoption)
                    .foregroundColor(Color("BK"))
                    .frame(width: 303, height: 68)
                    .background(Color("W"))
                    .cornerRadius(34)
            }

        }
        .padding(.bottom, 5)
    }
}

// 시간 선택 시트를 띄우기 위한 컨텍스트
private struct TimeEditing: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let initialTime: Date
    let onSave: (Date) -> Void

    static func == (lhs: TimeEditing, rhs: TimeEditing) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - 시간 선택 시트

private struct TimeWheelSheet: View {
    let title: String
    @State var time: Date
    let onDone: (Date) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .font(.F_Bodyoption)
                .padding(.top, 16)
                .padding(.bottom, 20)
            Text(selectedTimeText)
                .font(.F_Bodybtn)
                .padding(20)
                .frame(width: 350, height: 56, alignment: .leading)
                .background(Color("P100"))
                .cornerRadius(28)
                .padding(.horizontal,20)

            KoreanTimeWheelPicker(time: $time)
                .padding(.horizontal,20)

            AppButton(title: "다음", style: .pink, size: .large) {
                onDone(time)
                dismiss()
            }
        }
        .presentationDetents([.height(500)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color("W"))
    }

    private var selectedTimeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        let minute = Calendar.current.component(.minute, from: time)
        formatter.dateFormat = minute == 0 ? "a h시" : "a h시 m분"
        return formatter.string(from: time)
    }
}

// MARK: - 커스텀 시간 휠 피커 (시 · 분)

private struct KoreanTimeWheelPicker: View {
    @Binding var time: Date

    private static let hours = Array(0...23)
    private static let minutes = Array(stride(from: 0, through: 55, by: 5))

    var body: some View {
        HStack(spacing: 8) {
            WheelColumn(items: Self.hours, selection: hourBinding, loops: true) { "\($0)" }
            WheelColumn(items: Self.minutes, selection: minuteBinding, loops: true) { String(format: "%02d", $0) }
        }
    }

    private var hourBinding: Binding<Int> {
        Binding {
            Calendar.current.component(.hour, from: time)
        } set: { newValue in
            setHour(newValue)
        }
    }

    private var minuteBinding: Binding<Int> {
        Binding {
            roundedMinute
        } set: { newValue in
            let hour = Calendar.current.component(.hour, from: time)
            time = Calendar.current.date(bySettingHour: hour, minute: newValue, second: 0, of: time) ?? time
        }
    }

    // 휠 항목은 5분 단위라서 현재 분을 5분 단위로 내림
    private var roundedMinute: Int {
        min(55, (Calendar.current.component(.minute, from: time) / 5) * 5)
    }

    private func setHour(_ hour: Int) {
        time = Calendar.current.date(bySettingHour: hour, minute: roundedMinute, second: 0, of: time) ?? time
    }
}

// 한 열짜리 스냅 휠. 가운데로 스냅된 항목에 분홍 캡슐 하이라이트를 그린다.
// loops가 true면 항목을 여러 블록 반복 배치하고, 스크롤이 멈출 때마다 가운데 블록의
// 같은 항목으로 소리 없이 복귀시켜 무한 스크롤처럼 동작한다.
private struct WheelColumn<Item: Hashable>: View {
    let items: [Item]
    @Binding var selection: Item
    var loops: Bool = false
    let label: (Item) -> String

    @State private var scrolledIndex: Int?

    private let rowWidth: CGFloat = 80
    private let rowHeight: CGFloat = 48
    private let rowSpacing: CGFloat = 4
    private let visibleRows = 5

    // 반복 블록 수 (홀수로 두고 가운데 블록에서 시작)
    private var repetitions: Int { loops ? 101 : 1 }
    private var centerBase: Int { items.count * (repetitions / 2) }

    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: rowSpacing) {
                ForEach(0..<(items.count * repetitions), id: \.self) { index in
                    Text(label(items[index % items.count]))
                        .font(.F_Navigation)
                        .foregroundColor(color(for: index))
                        .frame(width: rowWidth, height: rowHeight)
                        .background {
                            if index == scrolledIndex {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("P050"))
                            }
                        }
                        .id(index)
                }
            }
            .scrollTargetLayout()
        }
        .frame(width: rowWidth,
               height: rowHeight * CGFloat(visibleRows) + rowSpacing * CGFloat(visibleRows - 1))
        .contentMargins(.vertical, (rowHeight + rowSpacing) * CGFloat(visibleRows / 2), for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $scrolledIndex, anchor: .center)
        .scrollIndicators(.hidden)
        .onAppear {
            scrolledIndex = centerBase + (items.firstIndex(of: selection) ?? 0)
        }
        .onChange(of: scrolledIndex) { _, newValue in
            guard let newValue else { return }
            let item = items[newValue % items.count]
            if item != selection { selection = item }
        }
        .onChange(of: selection) { _, newValue in
            guard let current = scrolledIndex, items[current % items.count] != newValue else { return }
            scrolledIndex = (current / items.count) * items.count + (items.firstIndex(of: newValue) ?? 0)
        }
        .onScrollPhaseChange { _, newPhase in
            // 멈추면 가운데 블록으로 복귀 (같은 항목 위치라 화면상 변화 없음)
            guard loops, newPhase == .idle, let current = scrolledIndex else { return }
            let centered = centerBase + (current % items.count)
            if centered != current { scrolledIndex = centered }
        }
        .sensoryFeedback(.selection, trigger: scrolledIndex)
    }

    // 가운데 칸 P400, 위아래 한 칸 G200, 그 밖은 G100
    private func color(for index: Int) -> Color {
        guard let scrolledIndex else { return Color("G100") }
        switch abs(index - scrolledIndex) {
        case 0: return Color("P400")
        case 1: return Color("G200")
        default: return Color("G100")
        }
    }
}

#Preview {
    GoalSettingView(onClose: {})
}

#Preview("설정 3") {
    GoalSettingView(onClose: {}, startStep: 3)
}
