import SwiftUI

struct MyCatStorageView: View {
    @AppStorage("starCount") private var totalStars: Int = 0
    @AppStorage("catTypeRaw") private var catTypeRaw: String = CatType.type4.rawValue
    @AppStorage("materialProgress") private var materialProgress: Double = 0.0
    @AppStorage("ownedItemIds") private var ownedItemsRaw: String = ""
    @AppStorage("foodItemQuantities") private var foodQuantitiesRaw: String = "{}"
    @AppStorage("appliedInteriorId") private var appliedInteriorId: String = ""

    @Binding var navPath: NavigationPath
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: ShopCategory = .food
    @State private var applyTarget: ShopItem? = nil
    @State private var displayProgress: Double = 0
    @State private var showFedAlert: Bool = false
    @State private var showInteriorAppliedAlert: Bool = false
    @State private var showHPInfo: Bool = false
    private let useHPTooltip = true  // true: 작은 팝업, false: 전체 알림창

    private var catType: CatType { CatType(rawValue: catTypeRaw) ?? .type4 }

    private var roomBackgroundName: String {
        guard !appliedInteriorId.isEmpty,
              let item = ShopItem.samples.first(where: { $0.id == appliedInteriorId }),
              let bgName = item.backgroundImageName else { return "room1" }
        return bgName
    }

    private var foodHPMultiplier: Double {
        switch HabitStore.profile?.totalWeeks ?? 4 {
        case 2:  return 6.0
        case 6:  return 2.0
        default: return 3.5
        }
    }

    private func hpGain(for item: ShopItem) -> Int {
        Int((Double(item.starPrice) * foodHPMultiplier).rounded())
    }

    private var progressColor: Color {
        if materialProgress <= 0.30 { Color("B300") }
        else if materialProgress <= 0.60 { Color("P300") }
        else { Color("P400") }
    }

    private var catImageName: String {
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
        if displayProgress < 0.25 {
            bodyType = "Overweight"
        } else if displayProgress < 0.50 {
            bodyType = "Chubby"
        } else if displayProgress < 0.75 {
            bodyType = "Default"
        } else {
            bodyType = "Healthy"
        }
        return "label=\(label), type=\(bodyType)"
    }

    private var ownedItemIds: Set<String> {
        Set(ownedItemsRaw.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    private var foodQuantities: [String: Int] {
        (try? JSONDecoder().decode([String: Int].self, from: Data(foodQuantitiesRaw.utf8))) ?? [:]
    }

    private var filteredItems: [ShopItem] {
        if selectedCategory == .food {
            return ShopItem.samples
                .filter { $0.category == .food && (foodQuantities[$0.id] ?? 0) > 0 }
                .sorted { $0.starPrice < $1.starPrice }
        }
        if selectedCategory == .interior {
            let defaults = ShopItem.samples.filter { $0.category == .interior && $0.isDefaultOwned }
            let owned = ShopItem.samples.filter { $0.category == .interior && !$0.isDefaultOwned && ownedItemIds.contains($0.id) }
            return (defaults + owned).sorted { $0.starPrice < $1.starPrice }
        }
        return ShopItem.samples.filter { ownedItemIds.contains($0.id) && $0.category == selectedCategory }
    }

    private func applyItem(_ item: ShopItem) {
        if item.category == .food {
            materialProgress = min(materialProgress + Double(item.starPrice) * foodHPMultiplier / 100.0, 1.0)
            var quantities = foodQuantities
            let newQty = (quantities[item.id] ?? 0) - 1
            if newQty <= 0 {
                quantities.removeValue(forKey: item.id)
            } else {
                quantities[item.id] = newQty
            }
            if let data = try? JSONEncoder().encode(quantities),
               let str = String(data: data, encoding: .utf8) {
                foodQuantitiesRaw = str
            }
        } else if item.category == .interior {
            appliedInteriorId = appliedInteriorId == item.id ? "" : item.id
        }
    }

    var body: some View {
        ZStack{
            GeometryReader { proxy in
                    Image(roomBackgroundName)
                        .resizable()
                        .frame(width: 938, height: 938, alignment: .top)
                        .clipped()
                        .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
                        .offset(y: -80)
                }
                .ignoresSafeArea()
            
            VStack{
                Image(catImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)
                    .padding(.top, 180)
                Spacer()
            }
            
            VStack(spacing: 0) {
                topBar
                .padding(.bottom, 20)

                infoRow
                    .padding(.horizontal, 20)

                Spacer()

                bottomPanel
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { displayProgress = materialProgress }
        .onChange(of: materialProgress) { _, new in
            withAnimation(.easeOut(duration: 1.0)) {
                displayProgress = new
            }
        }
        .alert(
            applyTarget.map { item in
                if item.category == .interior {
                    return appliedInteriorId == item.id
                        ? "\(item.name) 적용을 해제할까요?"
                        : "\(item.name)을(를) 적용할까요?"
                }
                return "\(item.name)을(를) 마이캣에게 먹일까요?"
            } ?? "",
            isPresented: Binding(
                get: { applyTarget != nil },
                set: { if !$0 { applyTarget = nil } }
            ),
            presenting: applyTarget
        ) { item in
            Button(item.category == .interior && appliedInteriorId == item.id ? "해제할래요" : "적용할래요") {
                applyItem(item)
                applyTarget = nil
                if item.category == .food {
                    showFedAlert = true
                } else {
                    showInteriorAppliedAlert = true
                }
            }
            Button("안 할래요", role: .cancel) { applyTarget = nil }
        } message: { item in
            if item.category == .interior {
                if appliedInteriorId == item.id {
                    Text("지금 적용된 인테리어를 해제해요.")
                } else {
                    Text("방 배경이 바뀌어요!")
                }
            } else {
                Text("\(item.name)을(를) 먹이면 HP가 \(hpGain(for: item))% 늘어나요!")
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
        .alert("와! 너무 맛있게 먹었어요!", isPresented: $showFedAlert) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("마이켓이 이전보다 건강해졌어요!")
        }
        .alert("인테리어가 변경됐어요!", isPresented: $showInteriorAppliedAlert) {
            Button("확인", role: .cancel) { }
        } message: {
            Text("마이캣의 방이 새롭게 꾸며졌어요!")
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        ZStack {
            Text("마이캣 보관함")
                .font(.F_Navigation)
                .foregroundStyle(Color("BK"))
                .frame(maxWidth: .infinity, alignment: .center)

            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color("BK"))
                        .frame(width: 34, height: 34)
                }
                Spacer()
                Button { } label: {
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
    }

    // MARK: - Info Row (별 개수 + 남은 체력)

    private var infoRow: some View {
        VStack(spacing: 0){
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
                .padding(.vertical, 9.5)
                .padding(.leading, 12)
                .padding(.trailing, 16)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color("W")))

                Spacer()

                VStack(alignment: .center, spacing: 6) {
                    HStack(spacing: 2) {
                        Text("HP")
                            .font(.F_caption)
                            .foregroundStyle(Color("BK"))
                        Button { showHPInfo.toggle() } label: {
                            Image("ic_?")
                        }
                        Spacer()
                        Text("\(Int(displayProgress * 100))%")
                            .font(.F_Title)
                            .foregroundStyle(progressColor)
                            .contentTransition(.numericText())
                    }.frame(width: 170)

                    GeometryReader { _ in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color("P050"))
                                .frame(width: 166, height: 12)
                            RoundedRectangle(cornerRadius: 10)
                                .fill(progressColor)
                                .frame(width: max(166 * displayProgress, 0), height: 12)
                        }
                    }.frame(width: 166, height: 12)
                }
                .frame(width: 194, height: 56)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color("W")))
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
            .padding(.bottom, 9)
            
            HStack {
                AppButton(title: "상점", icon: "ic_shop", iconSize: 34, style: .pink, size: .medium) {
                    navPath.removeLast()
                    navPath.append(MyCatDestination.shop)
                }
                Spacer()
            }
        }
    }

    // MARK: - Bottom Panel

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color("G200"))
                .frame(width: 36, height: 5)
                .padding(.top, 9)
                .padding(.bottom, 6)
            categoryTabs
            Divider()
            itemGrid
        }
        .background(Color("W"))
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -2)
    }

    private var categoryTabs: some View {
        HStack(spacing: 70) {
            ForEach(ShopCategory.allCases, id: \.self) { category in
                Button {
                    selectedCategory = category
                } label: {
                    Image(category.iconName)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundStyle(selectedCategory == category ? Color("P400") : Color("G200"))
                        .padding(.vertical, 12)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var itemGrid: some View {
        ScrollView {
            if filteredItems.isEmpty {
                Text("구매한 아이템이 없어요")
                    .font(.F_footnotemedium)
                    .foregroundStyle(Color("G300"))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
            } else {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3),
                    spacing: 12
                ) {
                    ForEach(filteredItems) { item in
                        StorageItemCell(
                            item: item,
                            quantity: item.category == .food ? (foodQuantities[item.id] ?? 0) : nil,
                            isApplied: item.category == .interior && appliedInteriorId == item.id
                        ) {
                            applyTarget = item
                        }
                    }
                }
                .padding(20)
            }
        }
        .frame(height: 290)
    }
}

// MARK: - StorageItemCell

struct StorageItemCell: View {
    let item: ShopItem
    var quantity: Int? = nil
    var isApplied: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                ZStack(alignment: .bottomTrailing) {
                    Image(item.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                    if let qty = quantity, qty > 0 {
                        Text("×\(qty)")
                            .font(.F_Title)
                            .foregroundStyle(Color("W"))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color("P400")))
                    }
                    if isApplied {
                        Text("적용중")
                            .font(.F_Title)
                            .foregroundStyle(Color("W"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color("P400")))
                    }
                }

                Text(item.name)
                    .font(.F_Title)
                    .foregroundStyle(Color("BK"))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.75)
                    .frame(height: 44, alignment: .center)
            }
        }
        .disabled(isApplied)
    }
}

#Preview {
    let quantities = ["bungeo": 2, "tuna_churu": 99, "sweet_potato": 3, "salmon_can": 1, "chicken_churu": 2, "duck_can": 1]
    if let data = try? JSONEncoder().encode(quantities),
       let str = String(data: data, encoding: .utf8) {
        UserDefaults.standard.set(str, forKey: "foodItemQuantities")
    }
    return MyCatStorageView(navPath: .constant(NavigationPath()))
}
