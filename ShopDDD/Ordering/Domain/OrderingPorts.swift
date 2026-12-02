import Foundation

/// Ordering context · Repository (port)
/// Sends a placed order to the backend and returns its confirmation number.
protocol OrderRepository: Sendable {
    func submit(_ order: Order) async throws -> String
}

enum PaymentError: Error, Equatable {
    case declined
}

/// Ordering context · Port to the Payment context
protocol PaymentService: Sendable {
    func charge(_ amount: Money, orderID: UUID) async throws
}
