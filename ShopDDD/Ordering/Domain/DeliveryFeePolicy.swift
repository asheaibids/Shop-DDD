import Foundation

/// Ordering context · Domain Service
/// A business rule that doesn't belong to a single entity:
/// delivery is free from 50 upward, otherwise a flat fee applies.
struct DeliveryFeePolicy: Sendable {
    var freeDeliveryThreshold: Decimal = 50
    var standardFeeCents: Int = 399

    func fee(for subtotal: Money) -> Money {
        if subtotal.amount >= freeDeliveryThreshold {
            return .zero(subtotal.currency)
        }
        return Money(amount: Decimal(standardFeeCents) / 100, currency: subtotal.currency)
    }
}
