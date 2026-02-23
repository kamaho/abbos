import Foundation

struct CurrencyFormatter {
    static func format(_ amount: Decimal, currency: String = "NOK") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.maximumFractionDigits = amount.isWholeNumber ? 0 : 2
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount) kr"
    }

    static func formatShort(_ amount: Decimal, currency: String = "NOK") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.maximumFractionDigits = amount.isWholeNumber ? 0 : 2
        let formatted = formatter.string(from: amount as NSDecimalNumber) ?? "\(amount)"
        return "\(formatted) kr"
    }
}

extension Decimal {
    var isWholeNumber: Bool {
        let rounded = NSDecimalNumber(decimal: self).rounding(accordingToBehavior: nil)
        return self == rounded.decimalValue
    }
}
