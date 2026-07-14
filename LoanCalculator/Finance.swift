//
//  Finance.swift
//  LoanCalculator
//
//  Shared loan math and number formatting.
//

import Foundation

enum Finance {
    /// Standard amortized monthly payment.
    /// - Returns: the fixed monthly payment, or `nil` if inputs are invalid.
    static func monthlyPayment(amount: Double, annualRate: Double, years: Int) -> Double? {
        guard amount > 0, annualRate >= 0, years > 0 else { return nil }
        let months = Double(years * 12)
        if annualRate == 0 {
            return amount / months
        }
        let r = annualRate / 100.0 / 12.0
        return amount * r * pow(1 + r, months) / (pow(1 + r, months) - 1)
    }

    private static let wholeCurrency: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "en_US")
        f.maximumFractionDigits = 0
        return f
    }()

    /// Compact currency without cents, e.g. `$320,000` — used in list rows.
    static func shortCurrency(_ value: Double) -> String {
        wholeCurrency.string(from: NSNumber(value: value)) ?? "$0"
    }

    /// Rate formatted like `6.5%` (trailing zeros trimmed).
    static func rateString(_ rate: Double) -> String {
        let s = String(format: "%.2f", rate)
            .replacingOccurrences(of: #"\.?0+$"#, with: "", options: .regularExpression)
        return "\(s)%"
    }

    /// Term formatted like `30 yrs`.
    static func termString(_ years: Int) -> String {
        "\(years) yrs"
    }
}
