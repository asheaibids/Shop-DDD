import Foundation

/// Cart context · Infrastructure
/// Keeps the cart in memory for the demo. A real app might persist it with SwiftData or on disk.
/// An actor, so the Home and Cart screens can safely use it at the same time.
actor InMemoryCartRepository: CartRepository {
    private var cart: Cart

    init(cart: Cart = Cart()) {
        self.cart = cart
    }

    func load() async throws -> Cart {
        cart
    }

    func save(_ cart: Cart) async throws {
        self.cart = cart
    }
}
