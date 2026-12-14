import SwiftUI

struct MyCatView: View {
    let isTabActive: Bool

    @Environment(\.scenePhase) private var scenePhase

    @AppStorage("catTypeRaw") private var catTypeRaw: String = CatType.type4.rawValue
    @AppStorage("starCount") private var totalStars: Int = 0
    @AppStorage("materialProgress") private var materialProgress: Double = 0.0
    @AppStorage("lastHPDecayDate") private var lastHPDecayDate: String = ""
    @AppStorage("appliedInteriorId") private var appliedInteriorId: String = ""

    @State private var navPath = NavigationPath()
    @State private var showHPInfo = false
    private let useHPTooltip = false  // true: 작은 팝업, false: 전체 알림창

    private var catType: CatType { CatType(rawValue: catTypeRaw) ?? .type4 }
    private var catContent: CatTypeContent { CatTypeRepository.content(for: catType) }

    private var roomBackgroundName: String {
        guard !appliedInteriorId.isEmpty,
              let item = ShopItem.samples.first(where: { $0.id == appliedInteriorId }),
              let bgName = item.backgroundImageName else { return "room1" }
        return bgName
    }

    private var dailyHPDecay: Double {
        switch HabitStore.profile?.totalWeeks ?? 4 {
        case 2:  return 0.03
        case 6:  return 0.015
        default: return 0.02
        }
    }

    private func applyDailyDecay() {
        let today = HabitProgressStore.todayID()
        guard lastHPDecayDate != today else { return }
        guard !lastHPDecayDate.isEmpty else {
            lastHPDecayDate = today
            return
        }
        let parse: (String) -> Date? = { id in
            let p = id.split(separator: "-").compactMap { Int($0) }
            guard p.count == 3 else { return nil }
            return Calendar.current.date(from: DateComponents(year: p[0], month: p[1], day: p[2]))
        }
        guard let last = parse(lastHPDecayDate), let now = parse(today) else {
            lastHPDecayDate = today
            return
        }
        let days = Calendar.current.dateComponents([.day], from: last, to: now).day ?? 0
        if days > 0 {
            materialProgress = max(materialProgress - dailyHPDecay * Double(days), 0)
            lastHPDecayDate = today
        }
    }

    private var progressColor: Color {
        if materialProgress <= 0.30 { Color("B300") }
        else if materialProgress <= 0.60 { Color("P300") }
        else { Color("P400") }
    }

    private var myCatImageName: String {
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

    var body: some View {
        NavigationStack(path: $navPath) {
            ZStack{
                GeometryReader { proxy in
                        Image(roomBackgroundName)
                            .resizable()
                            .frame(width: 938, height: 938, alignment: .top)
                            .clipped()
                            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
                    }
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // 상단 바
                    ZStack {
                        Text("마이캣")
                            .font(.F_Navigation)
                            .foregroundStyle(Color("BK"))
                            .frame(maxWidth: .infinity, alignment: .center)
                        
                        HStack {
                            Spacer()
                            Button {
                            } label: {
                                Image("ic_setting")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 34, height: 34)
                                    .foregroundStyle(Color("G500"))
                            }
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                    
                    // 별 & 재료 진행률
                    VStack(spacing: 9){
                        HStack(alignment: .top, spacing: 0) {
                            HStack(spacing: 8) {
                                Image("ic_star")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 40, height: 40)
                                    .foregroundStyle(Color("P400"))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("내가 모은 별")
                                        .font(.F_footnotemedium)
                                        .foregroundStyle(Color("G400"))
                                    Text("\(totalStars)개")
                                        .font(.F_Title)
                                        .foregroundStyle(Color("P400"))
                                }
                            }
                            .padding(.vertical,9.5)
                            .padding(.leading,12)
                            .padding(.trailing,16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("W"))
                            )
                            Spacer()
                            // 재료 진행률
                            VStack(alignment: .center, spacing: 6) {
                                HStack(spacing: 2) {
                                    Text("HP")
                                        .font(.F_caption)
                                        .foregroundStyle(Color("BK"))
                                    Button{
                                        showHPInfo.toggle()
                                    } label: {
                                        Image("ic_?")
                                    }
                                    Spacer()
                                    Text("\(Int(materialProgress * 100))%")
                                        .font(.F_Title)
                                        .foregroundStyle(progressColor)
                                }.frame(width: 170)
                                
                                GeometryReader { _ in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color("P050"))
                                            .frame(width: 166, height: 12)
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(progressColor)
                                            .frame(width: max(166 * materialProgress, 0), height: 12)
                                    }
                                }.frame(width: 166, height: 12)
                            }
                            .frame(width: 194, height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("W"))
                            )
                            .overlay(alignment: .topLeading) {
                                if showHPInfo && useHPTooltip {
                                    Text("간식을 구매 후 먹이면,\n고양이의 HP가 올라가요!\n시간이 지날수록 다시 줄어들어요.")
                                        .font(.F_caption)
                                        .foregroundStyle(Color("BK"))
                                        .multilineTextAlignment(.leading)
                                        .padding(10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color("W"))
                                                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 2)
                                        )
                                        .fixedSize()
                                        .offset(x: 0, y: 60)
                                }
                            }
                        }
                        HStack{
                            AppButton(
                                title: "상점",
                                icon: "ic_shop",
                                iconSize: 34,
                                style: .pink,
                                size: .medium)
                            {
                                navPath.append(MyCatDestination.shop)
                            }
                             Button("HP 0%") {
                                 materialProgress = 0
                             }
                             .font(.F_Bodyregular)
                             .foregroundStyle(Color("G400"))
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    
                    Image(myCatImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 280, height: 280)
                    
                    Spacer()
                    
                    AppButton(
                        title: "마이캣 보관함 가기",
                        style: .pink,
                        size: .large
                    ) {
                        navPath.append(MyCatDestination.storage)
                    }.padding(20)
                }
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: MyCatDestination.self) { dest in
                    switch dest {
                    case .shop:    ShopView(navPath: $navPath)
                    case .storage: MyCatStorageView(navPath: $navPath)
                    }
                }
                .alert("HP란?", isPresented: Binding(
                    get: { showHPInfo && !useHPTooltip },
                    set: { if !$0 { showHPInfo = false } }
                )) {
                    Button("확인", role: .cancel) {}
                } message: {
                    Text("간식을 구매 후 먹이면,\n고양이의 HP가 올라가요!\n시간이 지날수록 다시 줄어들어요.")
                }
                .onAppear { applyDailyDecay() }
                .onChange(of: scenePhase) {
                    if scenePhase == .active { applyDailyDecay() }
                }
                .onChange(of: isTabActive) { _, active in
                    if !active { navPath = NavigationPath() }
                }
                
            }
        }
    }
}



#Preview {
    MyCatView(isTabActive: true)
}
