import Foundation

/// Catalog context · Use case
/// Returns the products for the home page.
struct GetFeaturedProductsUseCase: Sendable {
    let products: any ProductRepository

    func execute() async throws -> [Product] {
        // Business rule: the home page never shows sold-out products.
        try await products.featuredProducts().filter(\.isInStock)
    }
}
