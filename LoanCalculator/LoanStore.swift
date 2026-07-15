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
    var repaymentType: RepaymentType
    var colorHex: UInt32

    init(id: UUID = UUID(), name: String, amount: Double, rate: Double,
         termYears: Int, repaymentType: RepaymentType = .fixed, colorHex: UInt32) {
        self.id = id
        self.name = name
        self.amount = amount
        self.rate = rate
        self.termYears = termYears
        self.repaymentType = repaymentType
        self.colorHex = colorHex
    }

    // Backward-compatible: loans saved before repaymentType existed default to reducing.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        amount = try c.decode(Double.self, forKey: .amount)
        rate = try c.decode(Double.self, forKey: .rate)
        termYears = try c.decode(Int.self, forKey: .termYears)
        repaymentType = try c.decodeIfPresent(RepaymentType.self, forKey: .repaymentType) ?? .fixed
        colorHex = try c.decode(UInt32.self, forKey: .colorHex)
    }

    var monthly: Double {
        Finance.monthlyPayment(amount: amount, annualRate: rate,
                               years: termYears, type: repaymentType) ?? 0
    }

    var statusColor: Color { Color(hex: colorHex) }
    var amountText: String { Finance.shortCurrency(amount) }
    var rateText: String { Finance.rateString(rate) }
    var termText: String { Finance.termString(termYears) }
    var typeText: String { repaymentType.label }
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
            loans = []
        }
    }

    var totalDebt: Double { loans.reduce(0) { $0 + $1.amount } }
    var monthlyDue: Double { loans.reduce(0) { $0 + $1.monthly } }

    func add(name: String, amount: Double, rate: Double, years: Int,
             type: RepaymentType) {
        let color = LoanStore.cycle[loans.count % LoanStore.cycle.count]
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        loans.append(
            Loan(name: trimmed.isEmpty ? "Untitled Loan" : trimmed,
                 amount: amount, rate: rate, termYears: years,
                 repaymentType: type, colorHex: color)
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
}
