import Foundation

enum OrderError: Error, Equatable {
    case emptyCart
    case belowMinimum
    case alreadyPlaced
}

/// Ordering context · Entity (lives inside the Order aggregate)
/// A line on an order. Note: this is NOT the same model as `CartItem`.
/// Once an order exists its lines are fixed, so they are immutable.
struct OrderLine: Equatable, Sendable {
    let productID: String
    let name: String
    let unitPrice: Money
    let quantity: Int

    var total: Money { unitPrice.times(quantity) }
}

/// Ordering context · Aggregate Root
struct Order: Identifiable, Equatable, Sendable {
    enum Status: Equatable, Sendable {
        case draft
        case placed
    }

    /// Business rule: the subtotal must reach this amount before delivery.
    static let minimumSubtotal: Decimal = 10

    let id: UUID
    let lines: [OrderLine]
    let deliveryFee: Money
    private(set) var status: Status = .draft
    private(set) var deliveryAddress: Address?

    init(id: UUID = UUID(), lines: [OrderLine], feePolicy: DeliveryFeePolicy) throws {
        guard !lines.isEmpty else { throw OrderError.emptyCart }
        self.id = id
        self.lines = lines
        self.deliveryFee = feePolicy.fee(for: Order.sum(of: lines))
    }

    var currency: String { lines[0].unitPrice.currency }
    var subtotal: Money { Order.sum(of: lines) }
    var total: Money { subtotal + deliveryFee }
    var meetsMinimum: Bool { subtotal.amount >= Order.minimumSubtotal }

    /// How much more the customer must add to reach the minimum (nil when already reached).
    var amountMissingForMinimum: Money? {
        meetsMinimum ? nil : Money(amount: Order.minimumSubtotal, currency: currency) - subtotal
    }

    mutating func place(to address: Address) throws {
        guard status == .draft else { throw OrderError.alreadyPlaced }
        guard meetsMinimum else { throw OrderError.belowMinimum }
        deliveryAddress = address
        status = .placed
    }

    private static func sum(of lines: [OrderLine]) -> Money {
        lines.dropFirst().reduce(lines[0].total) { $0 + $1.total }
    }
}
