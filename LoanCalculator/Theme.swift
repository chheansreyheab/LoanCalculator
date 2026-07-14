//
//  Theme.swift
//  LoanCalculator
//
//  Semantic color palette (light + dark) and formatting helpers.
//  Colors mirror the Android app's design tokens.
//

import SwiftUI
import Foundation

/// Semantic app colors. Background/text/accent tokens adapt to light & dark;
/// the `category*` colors are fixed accents used for status dots and icon tiles.
enum Palette {
    // Backgrounds
    static let bright        = Color(light: 0xFFFFFF, dark: 0x303751) // bgBright
    static let background     = Color(light: 0xFDFDFD, dark: 0x060A1A) // bgPrimary
    static let card           = Color(light: 0xF0F1F3, dark: 0x1B2133) // bgSecondary
    static let surface        = Color(light: 0xE2E4E8, dark: 0x4D5369) // bgTertiary
    static let highlight      = Color(light: 0xCDD8FA, dark: 0x152A69) // bgHighlight

    // Text / foreground ramp
    static let textPrimary    = Color(light: 0x1F1F1F, dark: 0xFCFCFC) // primary
    static let textSecondary  = Color(light: 0x8C8C8C, dark: 0xF0F0F0) // secondary
    static let textTertiary   = Color(light: 0xBFBFBF, dark: 0xD9D9D9) // tertiary
    static let quaternary     = Color(light: 0xD9D9D9, dark: 0xBFBFBF) // quaternary

    // Accent
    static let accent         = Color(light: 0x2E5DEA, dark: 0x7B99F2)
    static let accentTint     = Color(light: 0xEAEFFD, dark: 0x1A3585)
    static let onAccent       = Color(light: 0xFFFFFF, dark: 0x152A69)

    // Feedback
    static let error          = Color(light: 0xEA2E2E, dark: 0xEE5454)
    static let border         = Color(light: 0xD9D9D9, dark: 0x8C8C8C)

    // Fixed category accents (status dots, settings icon tiles, summary values)
    static let categoryGreen  = Color(hex: 0x4CAF50)
    static let categoryBlue   = Color(hex: 0x4FC3F7)
    static let categoryOrange = Color(hex: 0xFF7043)
    static let categoryPurple = Color(hex: 0x6C63FF)
    static let categoryAmber  = Color(hex: 0xFFB74D)
    static let categoryGold   = Color(hex: 0xFFD700)
}

extension Color {
    /// Create a `Color` from a 24-bit RGB hex integer, e.g. `0x6C63FF`.
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    /// Adaptive color that resolves to `light` or `dark` per the active trait.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light)
        })
    }
}

extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgb >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgb & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}

/// Currency formatter fixed to the US locale so results are stable regardless
/// of the device locale (comma-decimal locales otherwise break parsing/format).
enum CurrencyFormat {
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "en_US")
        return f
    }()

    static func string(from value: Double) -> String {
        formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
}
