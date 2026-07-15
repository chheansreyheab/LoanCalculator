//
//  ContentView.swift
//  LoanCalculator
//
//  Root tab navigation.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @StateObject private var store = LoanStore()
    @AppStorage("darkMode") private var darkMode = false

    init() {
        // Style the bottom tab bar to match the dark theme.
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Palette.card)

        let itemAppearance = UITabBarItemAppearance()
        let selected = UIColor(Palette.accent)
        let unselected = UIColor(Palette.textSecondary)
        itemAppearance.selected.iconColor = selected
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: selected]
        itemAppearance.normal.iconColor = unselected
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: unselected]
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            LoanCalculatorView()
                .tag(0)
                .tabItem {
                    Label("Calculator", systemImage: "plus.forwardslash.minus")
                }

            LoansView(selectedTab: $selectedTab)
                .tag(1)
                .tabItem {
                    Label("Loans", systemImage: "rectangle.stack")
                }

            SettingsView()
                .tag(2)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(Palette.accent)
        .preferredColorScheme(darkMode ? .dark : .light)
        .environmentObject(store)
    }
}

#Preview {
    ContentView()
}
