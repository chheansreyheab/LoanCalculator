
import SwiftUI

private struct LoanResult {
    let monthlyLabel: String
    let monthlyPayment: String
    let monthlyNote: String?
    let principal: String
    let totalInterest: String
    let totalPayment: String
}

private enum CalcField: Hashable { case amount, term, rate }

struct LoanCalculatorView: View {
    @EnvironmentObject private var store: LoanStore
    @State private var loanAmount = ""
    @State private var interestRate = ""
    @State private var loanTermYears = ""
    @State private var result: LoanResult?
    @State private var repaymentType: RepaymentType = .fixed
    @State private var showError = false
    @State private var showSaveDialog = false
    @State private var saveName = ""
    @State private var showSavedToast = false
    @FocusState private var focusedField: CalcField?

    var body: some View {
        NavigationStack {
            ZStack {
                Palette.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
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
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                    // Tapping empty space (gaps, background) dismisses the keyboard.
                    // Text fields and buttons handle their own taps and take priority.
                    .contentShape(Rectangle())
                    .onTapGesture { focusedField = nil }
                }
                .scrollDismissesKeyboard(.interactively)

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
            .navigationTitle(AppTab.calculator.navigationTitle)
            .alert("Save Loan", isPresented: $showSaveDialog) {
                TextField("Loan name", text: $saveName)
                Button("Cancel", role: .cancel) { }
                Button("Save") { saveLoan() }
            } message: {
                Text("Give this loan a name to add it to My Loans.")
            }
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
        store.add(name: saveName, amount: amount, rate: rate, years: years, type: repaymentType)

        // Reset the form so the next loan starts fresh.
        focusedField = nil
        loanAmount = ""
        interestRate = ""
        loanTermYears = ""
        saveName = ""
        showError = false
        withAnimation { result = nil }

        withAnimation { showSavedToast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation { showSavedToast = false }
        }
    }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 16) {

            LoanInputField(label: "Amount", text: $loanAmount,
                           prefix: "", placeholder: "0",
                           field: .amount, focus: $focusedField)
            HStack(alignment: .center, spacing: 16){

                LoanInputField(label: "Loan Term", text: $loanTermYears,
                               suffix: "years", placeholder: "0", keyboard: .numberPad,
                               field: .term, focus: $focusedField)
                LoanInputField(label: "Interest Rate", text: $interestRate,
                               suffix: "%", placeholder: "0",
                               field: .rate, focus: $focusedField)
            }
            LoanRepaymentType(type: $repaymentType)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
            Text(r.monthlyLabel)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
            Text(r.monthlyPayment)
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white)
            if let note = r.monthlyNote {
                Text(note)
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

    private func summaryCard(_ r: LoanResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Payment Summary")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)
            SummaryRow(label: "Principal Amount", value: r.principal)
            Divider().overlay(Palette.surface)
            SummaryRow(label: "Repayment Type", value: repaymentType.label)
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
            let b = Finance.breakdown(amount: amount, annualRate: annualRate,
                                      years: years, type: repaymentType)
        else {
            result = nil
            showError = true
            return
        }

        let label = b.isLevel ? "Monthly Payment" : "First Monthly Payment"
        let note = b.isLevel
            ? nil
            : "Decreases to \(CurrencyFormat.string(from: b.lastPayment)) by the final month"

        showError = false
        result = LoanResult(
            monthlyLabel: label,
            monthlyPayment: CurrencyFormat.string(from: b.firstPayment),
            monthlyNote: note,
            principal: CurrencyFormat.string(from: amount),
            totalInterest: CurrencyFormat.string(from: b.totalInterest),
            totalPayment: CurrencyFormat.string(from: b.totalPayment)
        )
    }
}
private struct LoanRepaymentType: View {
    @Binding var type: RepaymentType
    @State private var showInfo = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text("Repayment Type")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.textPrimary)
                Button { showInfo = true } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 15))
                        .foregroundStyle(Palette.accent)
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            HStack(spacing: 4) {
                ForEach(RepaymentType.allCases) { option in
                    let selected = option == type
                    Text(option.label)
                        .font(.system(size: 14, weight: selected ? .medium : .regular))
                        .foregroundStyle(selected
                                         ? Palette.textPrimary
                                         : Palette.textPrimary.opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selected ? Palette.background : Color.clear)
                        .clipShape(Capsule())
                        .contentShape(Capsule())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.15)) { type = option }
                        }
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 8)
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .sheet(isPresented: $showInfo) {
            RepaymentTypeInfoSheet()
                .presentationDetents([.height(400)])
                .presentationDragIndicator(.visible)
                .presentationBackground(Palette.background)
        }
    }
}

private struct RepaymentTypeInfoSheet: View {
    var body: some View {
        VStack(spacing: 12) {
            ForEach(RepaymentType.allCases) { type in
                RepaymentInfoCard(type: type)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct RepaymentInfoCard: View {
    let type: RepaymentType

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(type.question)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)
                .padding(.horizontal, 20)
                .padding(.top, 10)
            HStack(spacing: 8) {
                Capsule()
                    .fill(Palette.accent)
                    .frame(width: 3, height: 16)
                Text(type.headline)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Palette.textPrimary)
            }.padding(.horizontal, 20)
            Text(type.detail)
                .font(.system(size: 13))
                .foregroundStyle(Palette.textSecondary)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
        }
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 12))

    }
}

private struct LoanInputField: View {
    let label: String
    @Binding var text: String
    var prefix: String? = nil
    var suffix: String? = nil
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .decimalPad
    let field: CalcField
    @FocusState.Binding var focus: CalcField?

    private var isFocused: Bool { focus == field }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isFocused ? Palette.accent : Palette.textSecondary)

            HStack(spacing: 4) {
                if let prefix {
                    Text(prefix)
                        .foregroundStyle(isFocused ? Palette.accent : Palette.textSecondary)
                }
                TextField("", text: $text, prompt:
                    Text(placeholder).foregroundStyle(Palette.textSecondary.opacity(0.5)))
                    .keyboardType(keyboard)
                    .foregroundStyle(Palette.textPrimary)
                    .tint(Palette.accent)
                    .focused($focus, equals: field)
                if let suffix {
                    Text(suffix)
                        .foregroundStyle(isFocused ? Palette.accent : Palette.textSecondary)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isFocused ? Palette.accent : Color.clear, lineWidth: 1.5)
            )
      
            .contentShape(RoundedRectangle(cornerRadius: 12))
            .onTapGesture { focus = field }
        }
        .animation(.easeInOut(duration: 0.15), value: isFocused)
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
