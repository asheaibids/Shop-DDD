import Foundation

/// Catalog context · Repository (port)
/// The domain only knows this protocol. Infrastructure decides where products come from.
protocol ProductRepository: Sendable {
    func featuredProducts() async throws -> [Product]
    func product(id: String) async throws -> Product
}
