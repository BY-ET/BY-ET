import SwiftUI

struct ShopView: View {
    @AppStorage("starCount") private var totalStars: Int = 0
    @AppStorage("catTypeRaw") private var catTypeRaw: String = CatType.type4.rawValue
    @AppStorage("materialProgress") private var materialProgress: Double = 0.3
    @AppStorage("ownedItemIds") private var ownedItemsRaw: String = ""
    @AppStorage("foodItemQuantities") private var foodQuantitiesRaw: String = "{}"

    @Binding var navPath: NavigationPath
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: ShopCategory = .food
    @State private var purchaseTarget: ShopItem? = nil
    @State private var insufficientTarget: ShopItem? = nil
    @State private var showPurchasedAlert: Bool = false

    private var catType: CatType { CatType(rawValue: catTypeRaw) ?? .type4 }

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
        if materialProgress <= 0.30 {
            bodyType = "Overweight"
        } else if materialProgress <= 0.60 {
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
        ShopItem.samples
            .filter { $0.category == selectedCategory }
            .sorted { $0.starPrice < $1.starPrice }
    }

    private func purchase(_ item: ShopItem) {
        totalStars -= item.starPrice
        if item.category == .food {
            var quantities = foodQuantities
            quantities[item.id, default: 0] += 1
            if let data = try? JSONEncoder().encode(quantities),
               let str = String(data: data, encoding: .utf8) {
                foodQuantitiesRaw = str
            }
        } else {
            var ids = ownedItemIds
            ids.insert(item.id)
            ownedItemsRaw = ids.joined(separator: ",")
        }
    }

    var body: some View {
        ZStack{
            GeometryReader { proxy in
                Image("item_background1")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: proxy.size.width,
                        height: proxy.size.height
                    )
                    .clipped()
            }
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                topBar

                infoRow
                    .padding(.horizontal, 20)

                Spacer()

                Image(catImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)

                Spacer(minLength: 16)

                bottomPanel
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(
                purchaseTarget.map { "\($0.name)을 구매할까요?" } ?? "",
                isPresented: Binding(
                    get: { purchaseTarget != nil },
                    set: { if !$0 { purchaseTarget = nil } }
                ),
                presenting: purchaseTarget
            ) { item in
                Button("구매할래요") {
                    purchase(item)
                    purchaseTarget = nil
                    showPurchasedAlert = true
                }
                Button("안 할래요", role: .cancel) { purchaseTarget = nil }
            } message: { item in
                Text("구매를 위해 ★ \(item.starPrice)개가 필요해요!")
            }
            .alert("구매를 완료했어요!", isPresented: $showPurchasedAlert) {
                Button("확인", role: .cancel) { }
            } message: {
                Text("보관함에서 구매한 아이템을 마이캣에게 적용해 보세요!")
            }
            .alert(
                "내가 모은 별이 부족해요!",
                isPresented: Binding(
                    get: { insufficientTarget != nil },
                    set: { if !$0 { insufficientTarget = nil } }
                )
            ) {
                Button("확인") { insufficientTarget = nil }
            } message: {
                Text("별을 더 모은 후\n구매를 다시 시도해 주세요!")
            }
        }

    }

    // MARK: - Top Bar
    private var topBar: some View {
        ZStack {
            Text("상점")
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
            }
        }
        .padding(.horizontal, 25)
        .padding(.top, 12)
        .padding(.bottom, 20)
    }

    // MARK: - Info Row (별 개수 + 보관함 버튼)

    private var infoRow: some View {
        HStack(spacing: 0) {
            VStack(spacing: 9) {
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
                    // Button { totalStars += 5 } label: {
                    //     Text("+5")
                    //         .font(.F_Btnmedium)
                    //         .foregroundStyle(Color("W"))
                    //         .padding(.horizontal, 8)
                    //         .padding(.vertical, 4)
                    //         .background(Color("P400"))
                    //         .clipShape(Capsule())
                    // }
                }
                .padding(.vertical, 9.5)
                .padding(.horizontal, 12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color("W")))

                AppButton(title: "보관함", icon: "ic_storage", iconSize: 32, style: .blue, size: .medium) {
                    navPath.removeLast()
                    navPath.append(MyCatDestination.storage)
                }
            }
            Spacer()
        }
    }

    // MARK: - Bottom Panel

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            categoryTabs
            Divider()
            itemGrid
        }
        .background(Color("W"))
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -2)
    }

    private var categoryTabs: some View {
        HStack(spacing: 0) {
            ForEach(ShopCategory.allCases, id: \.self) { category in
                Button {
                    selectedCategory = category
                } label: {
                    Image(category.iconName)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundStyle(selectedCategory == category ? Color("P400") : Color("G300"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .overlay(
                            Rectangle()
                                .fill(selectedCategory == category ? Color("P400") : Color.clear)
                                .frame(height: 2),
                            alignment: .bottom
                        )
                }
            }
        }
    }

    private var itemGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3),
                spacing: 12
            ) {
                ForEach(filteredItems) { item in
                    ShopItemCell(item: item, isOwned: item.category != .food && ownedItemIds.contains(item.id)) {
                        if totalStars >= item.starPrice {
                            purchaseTarget = item
                        } else {
                            insufficientTarget = item
                        }
                    }
                }
            }
            .padding(16)
        }
        .frame(height: 260)
    }
}

// MARK: - ShopItemCell

struct ShopItemCell: View {
    let item: ShopItem
    let isOwned: Bool
    let onPurchase: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Image(item.imageName)
                .resizable()
                .scaledToFit()
                .aspectRatio(1, contentMode: .fit)

            Text(item.name)
                .font(.F_caption)
                .foregroundStyle(Color("BK"))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            if isOwned {
                Text("보유중")
                    .font(.F_Btnmedium)
                    .foregroundStyle(Color("W"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color("G300"))
                    .clipShape(Capsule())
            } else {
                Button(action: onPurchase) {
                    HStack(spacing: 4) {
                        Image("ic_star")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 14, height: 14)
                        Text("\(item.starPrice)개")
                            .font(.F_Btnmedium)
                    }
                    .foregroundStyle(Color("W"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color("P400"))
                    .clipShape(Capsule())
                }
            }
        }
    }
}

#Preview {
    ShopView(navPath: .constant(NavigationPath()))
}
