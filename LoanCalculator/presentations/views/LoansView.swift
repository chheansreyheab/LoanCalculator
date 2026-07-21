
import SwiftUI

struct LoansView: View {
    @EnvironmentObject private var store: LoanStore
    @Binding var selection: AppTab
    @State private var selectedLoan: Loan?

    var body: some View {
        NavigationStack {
            ZStack {
                Palette.background.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 0) {
                    Text("\(store.loans.count) active loans")
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.textSecondary)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)

                    HStack(spacing: 12) {
                        SummaryCard(label: "Total Debt",
                                    value: Finance.shortCurrency(store.totalDebt),
                                    color: Palette.categoryOrange)
                        SummaryCard(label: "Monthly Due",
                                    value: Finance.shortCurrency(store.monthlyDue),
                                    color: Palette.accent)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)

                    Text("Loan List")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Palette.textPrimary)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                    loanList
                }
                .padding(.top, 8)
            }
            .navigationTitle(AppTab.loans.navigationTitle)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { selection = .calculator } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationDestination(item: $selectedLoan) { loan in
                LoanDetailView(loan: loan)
            }
        }
    }

    @ViewBuilder
    private var loanList: some View {
        if store.loans.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "tray")
                    .font(.system(size: 40))
                    .foregroundStyle(Palette.textSecondary)
                Text("No loans yet")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
                Text("Tap + to open the Calculator and save a loan.")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.textSecondary.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 40)
        } else {
            List {
                ForEach(store.loans) { loan in
                    LoanCard(loan: loan)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedLoan = loan }
                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                store.delete(loan)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .tint(Palette.error)
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

private struct SummaryCard: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(Palette.textSecondary)
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct LoanCard: View {
    let loan: Loan

    var body: some View {
        HStack(spacing: 0) {
            Circle()
                .fill(loan.statusColor)
                .frame(width: 10, height: 10)
            Spacer().frame(width: 12)
            VStack(alignment: .leading, spacing: 4) {
                Text(loan.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.textPrimary)
                HStack(spacing: 10) {
                    LoanTag(text: loan.amountText)
                    LoanTag(text: loan.rateText)
                    LoanTag(text: loan.termText)
                }
                .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(loan.monthlyText)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(loan.statusColor)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct LoanTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(Palette.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

#Preview {
    LoansView(selection: .constant(.loans)).environmentObject(LoanStore())
}
