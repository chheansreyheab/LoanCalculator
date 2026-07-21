import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case calculator
    case loans
    case settings
    
    var id: String{
        rawValue
    }
    var title: String{
        rawValue.capitalized

    }

    var navigationTitle: String {
        switch self {
        case .calculator: "Calculator"
        case .loans: "Loans"
        case .settings: "Settings"
        }
    }
    var icon: Image{
        switch self {
        case .calculator:
            return Image(systemName: "plus.forwardslash.minus")
        case .loans:
            return Image(systemName: "rectangle.stack")
        case .settings:
            return Image(systemName: "gearshape.fill")
        }
    }
}
