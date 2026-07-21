
import Foundation

enum RepaymentType: String, Codable, CaseIterable, Identifiable {
    /// Equal installments: the same amount is paid every month (amortizing / EMI).
    case fixed
    /// Equal principal plus interest on the falling balance: payments start
    /// higher and decrease over time.
    case reducing

    var id: String { rawValue }

    var label: String {
        switch self {
        case .fixed:    return "Fixed"
        case .reducing: return "Reducing"
        }
    }

    /// Short subtitle under the segment (e.g. shown in the selector).
    var subtitle: String {
        switch self {
        case .fixed:    return "Same every month"
        case .reducing: return "Lower over time"
        }
    }

    /// Heading for the info sheet, phrased as a question.
    var question: String {
        switch self {
        case .fixed:    return "What is Fixed?"
        case .reducing: return "What is Reducing?"
        }
    }

    /// One-line highlight next to the accent bar in the info sheet.
    var headline: String {
        switch self {
        case .fixed:    return "Same amount every month"
        case .reducing: return "Higher at first, lower over time"
        }
    }

    /// Longer explanation shown in the info sheet.
    var detail: String {
        switch self {
        case .fixed:
            return "You pay the smae amount each minth until the loan is fully paid off. Easy to budget since you always know what's coming out of your paycheck."
        case .reducing:
            return "Your payment decreases each month as your rermaining balance shriniks. You'll pay less interest overall, but the early months cost more."
        }
    }
}

/// Full payment breakdown for a loan under the given repayment method.
struct LoanBreakdown {
    let firstPayment: Double
    let lastPayment: Double
    let totalInterest: Double
    let totalPayment: Double

    /// Whether the payment is the same every month.
    var isLevel: Bool { abs(firstPayment - lastPayment) < 0.005 }
}

enum Finance {

    /// Representative monthly payment: the level installment for `.fixed`,
    /// or the first (highest) payment for `.reducing`. `nil` for invalid input.
    static func monthlyPayment(amount: Double, annualRate: Double, years: Int,
                               type: RepaymentType = .fixed) -> Double? {
        breakdown(amount: amount, annualRate: annualRate, years: years, type: type)?.firstPayment
    }

    static func breakdown(amount: Double, annualRate: Double, years: Int,
                          type: RepaymentType) -> LoanBreakdown? {
        guard amount > 0, annualRate >= 0, years > 0 else { return nil }
        let months = Double(years * 12)
        let r = annualRate / 100.0 / 12.0

        switch type {
        case .fixed:
            // Equal installments (amortizing): the same payment every month.
            let monthly: Double
            if annualRate == 0 {
                monthly = amount / months
            } else {
                monthly = amount * r * pow(1 + r, months) / (pow(1 + r, months) - 1)
            }
            let total = monthly * months
            return LoanBreakdown(firstPayment: monthly, lastPayment: monthly,
                                 totalInterest: total - amount, totalPayment: total)

        case .reducing:
            // Equal principal + interest on the falling balance: payment declines.
            let principalPart = amount / months
            let first = principalPart + amount * r
            let last = principalPart + principalPart * r
            let totalInterest = r * amount * (months + 1) / 2
            return LoanBreakdown(firstPayment: first, lastPayment: last,
                                 totalInterest: totalInterest,
                                 totalPayment: amount + totalInterest)
        }
    }

    private static let wholeCurrency: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "en_US")
        f.maximumFractionDigits = 0
        return f
    }()


    static func shortCurrency(_ value: Double) -> String {
        wholeCurrency.string(from: NSNumber(value: value)) ?? "$0"
    }
    
    
    static func rateString(_ rate: Double) -> String {
        let s = String(format: "%.2f", rate)
            .replacingOccurrences(of: #"\.?0+$"#, with: "", options: .regularExpression)
        return "\(s)%"
    }

    static func termString(_ years: Int) -> String {
        "\(years) yrs"
    }
}
