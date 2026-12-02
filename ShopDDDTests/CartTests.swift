import Testing
@testable import ShopDDD

/// Domain tests: pure Swift, no UI, no network, no mocks needed.
/// This is one of the main payoffs of keeping business rules in the domain.
struct CartTests {
    private let burger = PricedProduct(id: "p1", name: "Burger", price: .usd(cents: 899), isInStock: true)
    private let soldOut = PricedProduct(id: "p9", name: "Fries", price: .usd(cents: 650), isInStock: false)

    @Test func addingTheSameProductTwiceMergesQuantities() throws {
        var cart = Cart()
        try cart.add(burger, quantity: Quantity(1))
        try cart.add(burger, quantity: Quantity(2))

        #expect(cart.items.count == 1)
        #expect(cart.items[0].quantity.value == 3)
        #expect(cart.itemCount == 3)
        #expect(cart.subtotal == Money.usd(cents: 2697))
    }

    @Test func outOfStockProductsAreRejected() {
        var cart = Cart()
        #expect(throws: CartError.outOfStock) {
            try cart.add(soldOut, quantity: Quantity(1))
        }
        #expect(cart.isEmpty)
    }

    @Test func quantityPerItemIsCappedAtTwenty() throws {
        var cart = Cart()
        try cart.add(burger, quantity: Quantity(20))
        #expect(throws: QuantityError.outOfRange) {
            try cart.add(burger, quantity: Quantity(1))
        }
        #expect(cart.items[0].quantity.value == 20)
    }

    @Test func settingQuantityToZeroRemovesTheItem() throws {
        var cart = Cart()
        try cart.add(burger, quantity: Quantity(2))
        try cart.setQuantity(of: "p1", to: 0)
        #expect(cart.isEmpty)
    }

    @Test func changingAnUnknownItemFails() {
        var cart = Cart()
        #expect(throws: CartError.itemNotFound) {
            try cart.setQuantity(of: "nope", to: 2)
        }
    }

    @Test(arguments: [0, -1, 21])
    func invalidQuantitiesCannotExist(value: Int) {
        #expect(throws: QuantityError.outOfRange) {
            try Quantity(value)
        }
    }
}
