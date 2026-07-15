//
//  SettingsView.swift
//  LoanCalculator
//
//  App preferences and about section.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("darkMode") private var darkMode = true
    @State private var notifications = true
    private let currency = "USD"
    private let lang = "English"

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Settings")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(Palette.textPrimary)

//                    profileCard

                    SettingsSection(title: "Preferences") {
                        ToggleSettingRow(icon: "moon.fill", iconColor: Palette.accent,
                                         label: "Dark Mode", isOn: $darkMode)
                        SettingsDivider()
                        ToggleSettingRow(icon: "bell.fill", iconColor: Palette.categoryBlue,
                                         label: "Payment Reminders", isOn: $notifications)
                        SettingsDivider()
                        /*InfoSettingRow(icon: "dollarsign", iconColor: Palette.categoryGreen,
                                       label: "Default Currency", value: currency)*/
                        InfoSettingRow(icon: "globe", iconColor: Palette.categoryGreen,
                                       label: "Language", value: lang)
                    }

                    /*SettingsSection(title: "Calculation") {
                        InfoSettingRow(icon: "percent", iconColor: Palette.categoryOrange,
                                       label: "Rate Type", value: "Annual")
                        SettingsDivider()
                        InfoSettingRow(icon: "calendar", iconColor: Palette.categoryAmber,
                                       label: "Compounding", value: "Monthly")
                    }*/

                    SettingsSection(title: "About") {
                        InfoSettingRow(icon: "info.circle.fill", iconColor: Palette.textSecondary,
                                       label: "App Version", value: "1.0.0")
                        SettingsDivider()
                        InfoSettingRow(icon: "lock.shield.fill", iconColor: Palette.textSecondary,
                                       label: "Privacy Policy", value: "")
                        SettingsDivider()
                        InfoSettingRow(icon: "star.fill", iconColor: Palette.categoryGold,
                                       label: "Rate the App", value: "")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
                .padding(.bottom, 16)
            }
        }
    }

    private var profileCard: some View {
        HStack(spacing: 16) {
            Text("JD")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Palette.onAccent)
                .frame(width: 56, height: 56)
                .background(Palette.accent)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("John Doe")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)
                Text("john.doe@email.com")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.textSecondary)
            }
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.textSecondary)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                content
            }
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity)
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

private struct SettingIcon: View {
    let systemName: String
    let color: Color

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 16))
            .foregroundStyle(color)
            .frame(width: 36, height: 36)
            .background(color.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct ToggleSettingRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            SettingIcon(systemName: icon, color: iconColor)
            Text(label)
                .font(.system(size: 15))
                .foregroundStyle(Palette.textPrimary)
                .padding(.leading, 14)
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Palette.accent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private struct InfoSettingRow: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String

    var body: some View {
        HStack {
            SettingIcon(systemName: icon, color: iconColor)
            Text(label)
                .font(.system(size: 15))
                .foregroundStyle(Palette.textPrimary)
                .padding(.leading, 14)
            Spacer()
            if value.isEmpty {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
            } else {
                Text(value)
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

private struct SettingsDivider: View {
    var body: some View {
        Divider()
            .overlay(Palette.surface)
            .padding(.leading, 66)
            .padding(.trailing, 16)
    }
}

#Preview {
    SettingsView()
}
