import Foundation
import Testing
@testable import ShopDDD

/// Application-layer tests: use cases with in-memory infrastructure.
struct UseCaseTests {
    /// Test double for the Cart → Catalog port.
    private struct StubPricing: ProductPricing {
        let stub: PricedProduct
        func product(id: String) async throws -> PricedProduct { stub }
    }

    private let pizza = PricedProduct(id: "p2", name: "Pizza", price: .usd(cents: 1250), isInStock: true)

    @Test func addToCartUsesTheCatalogPriceAndSavesTheCart() async throws {
        let carts = InMemoryCartRepository()
        let addToCart = AddToCartUseCase(carts: carts, pricing: StubPricing(stub: pizza))

        try await addToCart.execute(productID: "p2", quantity: 2)

        let saved = try await carts.load()
        #expect(saved.itemCount == 2)
        #expect(saved.subtotal == Money.usd(cents: 2500))
    }

    @Test func placingAnOrderEmptiesTheCartAndReturnsAConfirmation() async throws {
        var cart = Cart()
        try cart.add(pizza, quantity: Quantity(1))
        let carts = InMemoryCartRepository(cart: cart)

        let draft = try await PrepareCheckoutUseCase(carts: carts, feePolicy: DeliveryFeePolicy()).execute()
        let placeOrder = PlaceOrderUseCase(carts: carts, orders: MockOrderRepository(), payments: MockPaymentService())
        let confirmation = try await placeOrder.execute(draft, deliveryTo: Address(street: "1 Main St", city: "Beirut"))

        #expect(confirmation.hasPrefix("SH-"))
        let after = try await carts.load()
        #expect(after.isEmpty)
    }

    @Test func checkoutIsUnavailableForAnEmptyCart() async {
        let prepare = PrepareCheckoutUseCase(carts: InMemoryCartRepository(), feePolicy: DeliveryFeePolicy())
        await #expect(throws: OrderError.emptyCart) {
            try await prepare.execute()
        }
    }
}
