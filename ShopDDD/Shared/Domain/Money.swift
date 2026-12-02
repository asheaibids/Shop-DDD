import Foundation

/// Shared Kernel · Value Object
/// An amount of money in a specific currency. Immutable and compared by value.
struct Money: Equatable, Hashable, Sendable {
    let amount: Decimal
    let currency: String

    init(amount: Decimal, currency: String) {
        self.amount = amount
        self.currency = currency
    }

    /// Build from minor units (cents) to avoid floating-point rounding issues.
    static func usd(cents: Int) -> Money {
        Money(amount: Decimal(cents) / 100, currency: "USD")
    }

    static func zero(_ currency: String) -> Money {
        Money(amount: 0, currency: currency)
    }

    static func + (lhs: Money, rhs: Money) -> Money {
        precondition(lhs.currency == rhs.currency, "Cannot add \(lhs.currency) to \(rhs.currency)")
        return Money(amount: lhs.amount + rhs.amount, currency: lhs.currency)
    }

    static func - (lhs: Money, rhs: Money) -> Money {
        precondition(lhs.currency == rhs.currency, "Cannot subtract \(rhs.currency) from \(lhs.currency)")
        return Money(amount: lhs.amount - rhs.amount, currency: lhs.currency)
    }

    func times(_ multiplier: Int) -> Money {
        Money(amount: amount * Decimal(multiplier), currency: currency)
    }
}
