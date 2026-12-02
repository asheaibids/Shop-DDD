import Foundation

/// Ordering context · Use case
/// Turns the current cart into a draft order for the checkout screen.
/// The Cart → Ordering translation happens here: `CartItem` becomes `OrderLine`.
struct PrepareCheckoutUseCase: Sendable {
    let carts: any CartRepository
    let feePolicy: DeliveryFeePolicy

    func execute() async throws -> Order {
        let cart = try await carts.load()
        let lines = cart.items.map {
            OrderLine(productID: $0.productID, name: $0.name,
                      unitPrice: $0.unitPrice, quantity: $0.quantity.value)
        }
        return try Order(lines: lines, feePolicy: feePolicy)
    }
}

/// Ordering context · Use case
/// Orchestrates placing an order. The rules themselves live in `Order`.
struct PlaceOrderUseCase: Sendable {
    let carts: any CartRepository
    let orders: any OrderRepository
    let payments: any PaymentService

    /// - Returns: the confirmation number.
    func execute(_ draft: Order, deliveryTo address: Address) async throws -> String {
        var order = draft
        try order.place(to: address)                                   // 1. domain rules
        try await payments.charge(order.total, orderID: order.id)      // 2. pay
        let confirmation = try await orders.submit(order)              // 3. send to backend
        var cart = try await carts.load()                              // 4. empty the cart
        cart.clear()
        try await carts.save(cart)
        return confirmation
    }
}
