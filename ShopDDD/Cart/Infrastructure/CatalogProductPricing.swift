import Foundation

/// Cart context · Infrastructure · Anti-Corruption Layer
/// Translates the Catalog's `Product` into the Cart's `PricedProduct`.
/// This adapter is the ONLY place where the Cart context touches the Catalog,
/// so either side can change its model without breaking the other.
struct CatalogProductPricing: ProductPricing {
    let catalog: any ProductRepository

    func product(id: String) async throws -> PricedProduct {
        let product = try await catalog.product(id: id)
        return PricedProduct(
            id: product.id,
            name: product.name,
            price: product.price,
            isInStock: product.isInStock
        )
    }
}
