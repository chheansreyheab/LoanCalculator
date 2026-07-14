//
//  AddLoanView.swift
//  LoanCalculator
//
//  Sheet for adding a loan manually.
//

import SwiftUI

struct AddLoanView: View {
    /// Called with validated values when the user taps Save.
    let onSave: (_ name: String, _ amount: Double, _ rate: Double, _ years: Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var amount = ""
    @State private var rate = ""
    @State private var years = ""

    private var parsed: (Double, Double, Int)? {
        guard
            let a = Double(amount), let r = Double(rate), let y = Int(years),
            a > 0, r >= 0, y > 0
        else { return nil }
        return (a, r, y)
    }

    private var estimatedMonthly: Double? {
        guard let (a, r, y) = parsed else { return nil }
        return Finance.monthlyPayment(amount: a, annualRate: r, years: y)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Palette.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Field(label: "Loan Name", text: $name,
                              placeholder: "e.g. Home Mortgage", keyboard: .default)
                        Field(label: "Loan Amount", text: $amount,
                              prefix: "$", placeholder: "0.00")
                        Field(label: "Annual Interest Rate", text: $rate,
                              suffix: "%", placeholder: "0.00")
                        Field(label: "Loan Term", text: $years,
                              suffix: "years", placeholder: "0", keyboard: .numberPad)

                        if let monthly = estimatedMonthly {
                            HStack {
                                Text("Estimated Monthly")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Palette.textSecondary)
                                Spacer()
                                Text("\(CurrencyFormat.string(from: monthly))/mo")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(Palette.categoryBlue)
                            }
                            .padding(16)
                            .background(Palette.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Add Loan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Palette.card, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Palette.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let (a, r, y) = parsed {
                            onSave(name, a, r, y)
                            dismiss()
                        }
                    }
                    .tint(Palette.accent)
                    .disabled(parsed == nil)
                }
            }
        }
    }
}

private struct Field: View {
    let label: String
    @Binding var text: String
    var prefix: String? = nil
    var suffix: String? = nil
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .decimalPad

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
            HStack(spacing: 4) {
                if let prefix { Text(prefix).foregroundStyle(Palette.textSecondary) }
                TextField("", text: $text, prompt:
                    Text(placeholder).foregroundStyle(Palette.textSecondary.opacity(0.5)))
                    .keyboardType(keyboard)
                    .foregroundStyle(Palette.textPrimary)
                    .tint(Palette.accent)
                if let suffix { Text(suffix).foregroundStyle(Palette.textSecondary) }
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Palette.border, lineWidth: 1)
            )
        }
    }
}

#Preview {
    AddLoanView { _, _, _, _ in }
}
