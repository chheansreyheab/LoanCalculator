//
//  LoanDetailView.swift
//  LoanCalculator
//
//  Full breakdown for a single saved loan.
//

import SwiftUI

struct LoanDetailView: View {
    let loan: Loan

    private var breakdown: LoanBreakdown? {
        Finance.breakdown(amount: loan.amount, annualRate: loan.rate,
                          years: loan.termYears, type: loan.repaymentType)
    }

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    if let b = breakdown {
                        monthlyCard(b)
                        detailCard(b)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(loan.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func monthlyCard(_ b: LoanBreakdown) -> some View {
        VStack(spacing: 6) {
            Text(b.isLevel ? "Monthly Payment" : "First Monthly Payment")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
            Text(CurrencyFormat.string(from: b.firstPayment))
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
            if !b.isLevel {
                Text("Decreases to \(CurrencyFormat.string(from: b.lastPayment))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            LinearGradient(colors: [Palette.accent, Palette.categoryBlue],
                           startPoint: .leading, endPoint: .trailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func detailCard(_ b: LoanBreakdown) -> some View {
        VStack(spacing: 12) {
            row("Principal", Finance.shortCurrency(loan.amount))
            divider
            row("Interest Rate", loan.rateText)
            divider
            row("Term", loan.termText)
            divider
            row("Repayment Type", loan.typeText)
            divider
            row("Total Interest", CurrencyFormat.string(from: b.totalInterest),
                color: Palette.categoryOrange)
            divider
            row("Total Payment", CurrencyFormat.string(from: b.totalPayment),
                color: Palette.categoryGreen, bold: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var divider: some View {
        Divider().overlay(Palette.surface)
    }

    private func row(_ label: String, _ value: String,
                     color: Color = Palette.textPrimary, bold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Palette.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: bold ? 16 : 14, weight: bold ? .bold : .medium))
                .foregroundStyle(color)
        }
    }
}

#Preview {
    NavigationStack {
        LoanDetailView(loan: Loan(name: "Car Loan", amount: 28_500, rate: 4.9,
                                  termYears: 5, repaymentType: .reducing, colorHex: 0x4FC3F7))
    }
}
