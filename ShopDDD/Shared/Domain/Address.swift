import Foundation

enum AddressError: Error, Equatable {
    case incomplete
}

/// Shared Kernel · Value Object
/// A delivery address. Validates itself, so the rest of the app can trust it.
struct Address: Equatable, Hashable, Sendable {
    let street: String
    let city: String

    init(street: String, city: String) throws {
        let street = street.trimmingCharacters(in: .whitespacesAndNewlines)
        let city = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !street.isEmpty, !city.isEmpty else { throw AddressError.incomplete }
        self.street = street
        self.city = city
    }
}
