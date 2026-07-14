//
//  LoanCalculatorView.swift
//  LoanCalculator
//
//  Monthly payment calculator.
//

import SwiftUI

private struct LoanResult {
    let monthlyPayment: String
    let principal: String
    let totalInterest: String
    let totalPayment: String
}

struct LoanCalculatorView: View {
    @EnvironmentObject private var store: LoanStore
    @State private var loanAmount = ""
    @State private var interestRate = ""
    @State private var loanTermYears = ""
    @State private var result: LoanResult?
    @State private var showError = false
    @State private var showSaveDialog = false
    @State private var saveName = ""
    @State private var showSavedToast = false

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    inputCard

                    calculateButton

                    if let result {
                        monthlyHighlight(result)
                        summaryCard(result)
                        saveButton
                    } else if showError {
                        errorCard
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 32)
                .padding(.bottom, 16)
            }

            if showSavedToast {
                VStack {
                    Spacer()
                    Text("Saved to My Loans")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Palette.categoryGreen)
                        .clipShape(Capsule())
                        .padding(.bottom, 24)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .alert("Save Loan", isPresented: $showSaveDialog) {
            TextField("Loan name", text: $saveName)
            Button("Cancel", role: .cancel) { }
            Button("Save") { saveLoan() }
        } message: {
            Text("Give this loan a name to add it to My Loans.")
        }
    }

    private var saveButton: some View {
        Button {
            saveName = ""
            showSaveDialog = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                Text("Save to My Loans")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(Palette.accent)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Palette.accentTint)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func saveLoan() {
        guard
            let amount = Double(loanAmount),
            let rate = Double(interestRate),
            let years = Int(loanTermYears)
        else { return }
        store.add(name: saveName, amount: amount, rate: rate, years: years)
        withAnimation { showSavedToast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation { showSavedToast = false }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Loan Calculator")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Palette.textPrimary)
            Text("Estimate your monthly payments")
                .font(.system(size: 14))
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Loan Details")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)

            LoanInputField(label: "Loan Amount", text: $loanAmount,
                           prefix: "$", placeholder: "0.00")
            LoanInputField(label: "Annual Interest Rate", text: $interestRate,
                           suffix: "%", placeholder: "0.00")
            LoanInputField(label: "Loan Term", text: $loanTermYears,
                           suffix: "years", placeholder: "0", keyboard: .numberPad)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var calculateButton: some View {
        Button(action: calculate) {
            Text("Calculate")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Palette.onAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Palette.accent)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func monthlyHighlight(_ r: LoanResult) -> some View {
        VStack(spacing: 6) {
            Text("Monthly Payment")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
            Text(r.monthlyPayment)
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            LinearGradient(colors: [Palette.accent, Palette.categoryBlue],
                           startPoint: .leading, endPoint: .trailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func summaryCard(_ r: LoanResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Payment Summary")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)
            SummaryRow(label: "Principal Amount", value: r.principal)
            Divider().overlay(Palette.surface)
            SummaryRow(label: "Total Interest", value: r.totalInterest,
                       valueColor: Palette.categoryOrange)
            Divider().overlay(Palette.surface)
            SummaryRow(label: "Total Payment", value: r.totalPayment,
                       valueColor: Palette.categoryGreen, bold: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var errorCard: some View {
        Text("Please enter valid values for all fields.")
            .font(.system(size: 14))
            .foregroundStyle(Palette.error)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.error.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func calculate() {
        guard
            let amount = Double(loanAmount),
            let annualRate = Double(interestRate),
            let years = Int(loanTermYears),
            let monthly = Finance.monthlyPayment(amount: amount, annualRate: annualRate, years: years)
        else {
            result = nil
            showError = true
            return
        }

        let totalPayment = monthly * Double(years * 12)
        let totalInterest = totalPayment - amount

        showError = false
        result = LoanResult(
            monthlyPayment: CurrencyFormat.string(from: monthly),
            principal: CurrencyFormat.string(from: amount),
            totalInterest: CurrencyFormat.string(from: totalInterest),
            totalPayment: CurrencyFormat.string(from: totalPayment)
        )
    }
}

private struct LoanInputField: View {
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
                if let prefix {
                    Text(prefix).foregroundStyle(Palette.textSecondary)
                }
                TextField("", text: $text, prompt:
                    Text(placeholder).foregroundStyle(Palette.textSecondary.opacity(0.5)))
                    .keyboardType(keyboard)
                    .foregroundStyle(Palette.textPrimary)
                    .tint(Palette.accent)
                if let suffix {
                    Text(suffix).foregroundStyle(Palette.textSecondary)
                }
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

private struct SummaryRow: View {
    let label: String
    let value: String
    var valueColor: Color = Palette.textPrimary
    var bold: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Palette.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: bold ? 16 : 14, weight: bold ? .bold : .medium))
                .foregroundStyle(valueColor)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    LoanCalculatorView().environmentObject(LoanStore())
}
