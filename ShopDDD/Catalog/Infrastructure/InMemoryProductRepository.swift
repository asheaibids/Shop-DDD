import Foundation

/// Catalog context · Infrastructure
/// Sample data so the app runs without a backend. Swap for `APIProductRepository` in `AppContainer`.
struct InMemoryProductRepository: ProductRepository {
    private let all: [Product] = [
        Product(id: "p1", name: "Classic Burger", summary: "Beef patty, cheddar, pickles",
                price: .usd(cents: 899), symbolName: "takeoutbag.and.cup.and.straw", stock: 12),
        Product(id: "p2", name: "Margherita Pizza", summary: "Tomato, mozzarella, basil",
                price: .usd(cents: 1250), symbolName: "flame", stock: 8),
        Product(id: "p3", name: "Caesar Salad", summary: "Romaine, parmesan, croutons",
                price: .usd(cents: 750), symbolName: "leaf", stock: 20),
        Product(id: "p4", name: "Iced Coffee", summary: "Cold brew over ice",
                price: .usd(cents: 399), symbolName: "cup.and.saucer", stock: 30),
        Product(id: "p5", name: "Chocolate Cake", summary: "Rich dark chocolate slice",
                price: .usd(cents: 550), symbolName: "birthday.cake", stock: 5),
        // Sold out: hidden from Home by GetFeaturedProductsUseCase.
        Product(id: "p6", name: "Truffle Fries", summary: "Seasonal special",
                price: .usd(cents: 650), symbolName: "frying.pan", stock: 0),
    ]

    func featuredProducts() async throws -> [Product] {
        try await Task.sleep(for: .milliseconds(300)) // simulate network latency
        return all
    }

    func product(id: String) async throws -> Product {
        guard let product = all.first(where: { $0.id == id }) else {
            throw CatalogError.productNotFound
        }
        return product
    }
}
