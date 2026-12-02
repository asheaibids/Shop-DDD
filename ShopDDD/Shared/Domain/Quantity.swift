import Foundation

enum QuantityError: Error, Equatable {
    case outOfRange
}

/// Shared Kernel · Value Object
/// A quantity of a single item. An invalid quantity cannot exist:
/// the initializer enforces the business range (1...20).
struct Quantity: Equatable, Hashable, Sendable {
    static let allowedRange = 1...20

    let value: Int

    init(_ value: Int) throws {
        guard Quantity.allowedRange.contains(value) else { throw QuantityError.outOfRange }
        self.value = value
    }
}
