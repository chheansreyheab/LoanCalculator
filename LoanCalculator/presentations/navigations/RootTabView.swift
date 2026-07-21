
import SwiftUI

struct RootTabView: View {
    @State private var selection: AppTab = .calculator
    @StateObject private var store = LoanStore()
    @AppStorage("darkMode") private var darkMode = false

    init() {
        RootTabView.configureBars()
    }

    var body: some View {
        TabView(selection: $selection) {
            ForEach(AppTab.allCases) { tab in
                content(for: tab)
                    .tag(tab)
                    .tabItem { Label { Text(tab.title) } icon: { tab.icon } }
            }
        }
        .tint(Palette.accent)
        .preferredColorScheme(darkMode ? .dark : .light)
        .environmentObject(store)
    }

    @ViewBuilder
    private func content(for tab: AppTab) -> some View {
        switch tab {
        case .calculator: LoanCalculatorView()
        case .loans:      LoansView(selection: $selection)
        case .settings:   SettingsView()
        }
    }


    private static func configureBars() {
        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(Palette.card)

        let item = UITabBarItemAppearance()
        let selected = UIColor(Palette.accent)
        let unselected = UIColor(Palette.textSecondary)
        item.selected.iconColor = selected
        item.selected.titleTextAttributes = [.foregroundColor: selected]
        item.normal.iconColor = unselected
        item.normal.titleTextAttributes = [.foregroundColor: unselected]
        tab.stackedLayoutAppearance = item
        tab.inlineLayoutAppearance = item
        tab.compactInlineLayoutAppearance = item
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab

    }
}

#Preview {
    RootTabView()
}
