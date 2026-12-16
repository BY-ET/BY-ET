import SwiftUI

enum MainTab {
    case rutine
    case home
    case myCat
}

struct MainTabView: View {
    @AppStorage("catTypeRaw") private var catTypeRaw: String = CatType.type4.rawValue
    private var catType: CatType { CatType(rawValue: catTypeRaw) ?? .type4 }

    @State private var selectedTab: MainTab = .home
    @State private var showGoalAlert = false
    @State private var isGoalSetting = false
    @AppStorage("hasGoal") private var hasGoal: Bool = false
    @AppStorage("shouldOpenRutineTab") private var shouldOpenRutineTab: Bool = false

    private func tabIcon(_ name: String, tab: MainTab) -> Image {
        let color = UIColor(
            named: selectedTab == tab ? "P400" : "G200"
        ) ?? .gray

        let image = UIImage(named: name)?
            .withTintColor(color, renderingMode: .alwaysOriginal)

        return Image(uiImage: image ?? UIImage())
            .renderingMode(.original)
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RutineView(isTabActive: selectedTab == .rutine)
                .tabItem {
                    tabIcon("ic_rutin", tab: .rutine)
                }
                .tag(MainTab.rutine)

            HomeView()
                .tabItem {
                    tabIcon("ic_home", tab: .home)
                }
                .tag(MainTab.home)

            MyCatView(isTabActive: selectedTab == .myCat)
                .tabItem {
                    tabIcon("ic_mycat", tab: .myCat)
                }
                .tag(MainTab.myCat)
        }
        .tint(Color("P400"))
        .alert("목표를 설정해주세요!", isPresented: $showGoalAlert) {
            Button("목표 설정하기") { isGoalSetting = true }
            Button("다음에 하기", role: .cancel) { }
        } message: {
            Text("목표를 설정해야 오늘의 습관 카드(🔥)를 확인할 수 있어요.")
        }
        .fullScreenCover(isPresented: $isGoalSetting) {
            GoalSettingView(
                onClose: { isGoalSetting = false },
                catType: catType,
                onStart: {
                    hasGoal = true
                    isGoalSetting = false
                }
            )
        }
        .onAppear {
            if shouldOpenRutineTab && hasGoal {
                selectedTab = .rutine
                shouldOpenRutineTab = false
            }
        }
        .onChange(of: selectedTab) { _, newValue in
            if newValue == .rutine && !hasGoal {
                showGoalAlert = true
                selectedTab = .home
            }
        }
        .onChange(of: shouldOpenRutineTab) { _, newValue in
            if newValue && hasGoal {
                selectedTab = .rutine
                shouldOpenRutineTab = false
            }
        }
    }
}

#Preview {
    MainTabView()
}
