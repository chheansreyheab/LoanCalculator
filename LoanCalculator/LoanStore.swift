//
//  LoanStore.swift
//  LoanCalculator
//
//  Loan model + observable store persisted to UserDefaults.
//

import SwiftUI
import Combine

struct Loan: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var amount: Double
    var rate: Double
    var termYears: Int
    /// 24-bit RGB used for the status dot / accent.
    var colorHex: UInt32

    var monthly: Double {
        Finance.monthlyPayment(amount: amount, annualRate: rate, years: termYears) ?? 0
    }

    var statusColor: Color { Color(hex: colorHex) }
    var amountText: String { Finance.shortCurrency(amount) }
    var rateText: String { Finance.rateString(rate) }
    var termText: String { Finance.termString(termYears) }
    var monthlyText: String { "\(Finance.shortCurrency(monthly))/mo" }
}

@MainActor
final class LoanStore: ObservableObject {
    @Published var loans: [Loan] {
        didSet { save() }
    }

    private let key = "loans.v1"

    /// Palette cycled through when assigning a color to a new loan.
    private static let cycle: [UInt32] = [
        0x4CAF50, 0x4FC3F7, 0xFF7043, 0x6C63FF, 0xFFB74D,
    ]

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Loan].self, from: data) {
            loans = decoded
        } else {
            loans = LoanStore.seed
        }
    }

    var totalDebt: Double { loans.reduce(0) { $0 + $1.amount } }
    var monthlyDue: Double { loans.reduce(0) { $0 + $1.monthly } }

    func add(name: String, amount: Double, rate: Double, years: Int) {
        let color = LoanStore.cycle[loans.count % LoanStore.cycle.count]
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        loans.append(
            Loan(name: trimmed.isEmpty ? "Untitled Loan" : trimmed,
                 amount: amount, rate: rate, termYears: years, colorHex: color)
        )
    }

    func delete(at offsets: IndexSet) {
        loans.remove(atOffsets: offsets)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(loans) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// Sample loans shown on first launch.
    private static let seed: [Loan] = [
        Loan(name: "Home Mortgage", amount: 320_000, rate: 6.5, termYears: 30, colorHex: 0x4CAF50),
        Loan(name: "Car Loan",      amount: 28_500,  rate: 4.9, termYears: 5,  colorHex: 0x4FC3F7),
        Loan(name: "Personal Loan", amount: 12_000,  rate: 8.2, termYears: 3,  colorHex: 0xFF7043),
    ]
}
