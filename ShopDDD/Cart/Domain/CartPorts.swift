import Foundation

/// Cart context · Value Object
/// The Cart's own idea of a product: just what it needs to add it.
/// The Cart never imports the Catalog's `Product`.
struct PricedProduct: Equatable, Sendable {
    let id: String
    let name: String
    let price: Money
    let isInStock: Bool
}

/// Cart context · Port to another context
/// "What does this product cost right now, and can it be sold?"
/// Implemented in Infrastructure by an adapter over the Catalog (`CatalogProductPricing`).
protocol ProductPricing: Sendable {
    func product(id: String) async throws -> PricedProduct
}

/// Cart context · Repository (port)
protocol CartRepository: Sendable {
    func load() async throws -> Cart
    func save(_ cart: Cart) async throws
}
