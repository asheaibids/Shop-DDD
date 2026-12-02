import Foundation

/// Ordering context · Infrastructure
/// Stand-in for the orders API. Replace with a real implementation in `AppContainer`.
actor MockOrderRepository: OrderRepository {
    private(set) var submitted: [Order] = []

    func submit(_ order: Order) async throws -> String {
        try await Task.sleep(for: .milliseconds(500))
        submitted.append(order)
        return "SH-" + String(Int.random(in: 100_000...999_999))
    }
}

/// Ordering context · Infrastructure
/// Stand-in for a payment provider (Stripe, Apple Pay, ...). Always succeeds.
struct MockPaymentService: PaymentService {
    func charge(_ amount: Money, orderID: UUID) async throws {
        try await Task.sleep(for: .milliseconds(500))
    }
}
