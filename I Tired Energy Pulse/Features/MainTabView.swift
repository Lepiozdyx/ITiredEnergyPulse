import SwiftUI

struct RootView: View {
    @State private var router = Router()
    @State private var store = EnergyStore()
    @State private var adviceStore = AdviceStore()
    
    init() {
        DesignSystem.registerFonts()
    }
    
    var body: some View {
        NavigationStack(path: $router.path) {
            MainTabView()
                .environment(router)
                .environment(store)
                .environment(adviceStore)
                .navigationDestination(for: AppScreen.self) { screen in
                    switch screen {
                    case .main:
                        MainTabView()
                    }
                }
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    init() {
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            DesignSystem.Colors.background
                .ignoresSafeArea()
            
            TabView(selection: $selectedTab) {
                TodayView()
                    .tag(0)
                
                AdviceListView()
                    .tag(1)
                
                StatisticsView()
                    .tag(2)
            }
            
            CustomTabBar(selectedTab: $selectedTab)
                .padding(.bottom, 0)
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 40) {
            tabButton(icon: "TabHome", index: 0)
            tabButton(icon: "TabAdvice", index: 1)
            tabButton(icon: "TabStats", index: 2)
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 16)
        .background(DesignSystem.Colors.tabBackground)
        .clipShape(Capsule())
    }
    
    private func tabButton(icon: String, index: Int) -> some View {
        Button {
            selectedTab = index
        } label: {
            Image(selectedTab == index ? "\(icon)On" : "\(icon)Off")
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
        }
    }
}

#Preview {
    RootView()
}
