import Foundation

/// Cart context · Use case
/// Orchestration only: fetch the trusted price, load the cart, let the aggregate apply the rules, save.
struct AddToCartUseCase: Sendable {
    let carts: any CartRepository
    let pricing: any ProductPricing

    @discardableResult
    func execute(productID: String, quantity: Int = 1) async throws -> Cart {
        // The price comes from the catalog, never from the UI.
        let product = try await pricing.product(id: productID)
        var cart = try await carts.load()
        try cart.add(product, quantity: Quantity(quantity))
        try await carts.save(cart)
        return cart
    }
}

/// Cart context · Use case
struct GetCartUseCase: Sendable {
    let carts: any CartRepository

    func execute() async throws -> Cart {
        try await carts.load()
    }
}

/// Cart context · Use case
struct ChangeQuantityUseCase: Sendable {
    let carts: any CartRepository

    func execute(productID: String, to value: Int) async throws -> Cart {
        var cart = try await carts.load()
        try cart.setQuantity(of: productID, to: value)
        try await carts.save(cart)
        return cart
    }
}

/// Cart context · Use case
struct RemoveFromCartUseCase: Sendable {
    let carts: any CartRepository

    func execute(productID: String) async throws -> Cart {
        var cart = try await carts.load()
        cart.remove(productID: productID)
        try await carts.save(cart)
        return cart
    }
}
