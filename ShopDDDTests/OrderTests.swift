import Testing
@testable import ShopDDD

struct OrderTests {
    private let policy = DeliveryFeePolicy() // free from 50, otherwise 3.99

    private func line(cents: Int, quantity: Int = 1) -> OrderLine {
        OrderLine(productID: "p\(cents)", name: "Item", unitPrice: .usd(cents: cents), quantity: quantity)
    }

    private func address() throws -> Address {
        try Address(street: "1 Main St", city: "Beirut")
    }

    @Test func anOrderNeedsAtLeastOneLine() {
        #expect(throws: OrderError.emptyCart) {
            try Order(lines: [], feePolicy: policy)
        }
    }

    @Test func ordersBelowTheMinimumCannotBePlaced() throws {
        var order = try Order(lines: [line(cents: 500)], feePolicy: policy)

        #expect(order.meetsMinimum == false)
        #expect(order.amountMissingForMinimum == Money.usd(cents: 500))
        #expect(throws: OrderError.belowMinimum) {
            try order.place(to: address())
        }
        #expect(order.status == Order.Status.draft)
    }

    @Test func deliveryIsFreeFromFifty() throws {
        let order = try Order(lines: [line(cents: 2000, quantity: 3)], feePolicy: policy)
        #expect(order.deliveryFee == Money.usd(cents: 0))
        #expect(order.total == Money.usd(cents: 6000))
    }

    @Test func aStandardFeeAppliesBelowFifty() throws {
        let order = try Order(lines: [line(cents: 2000)], feePolicy: policy)
        #expect(order.deliveryFee == Money.usd(cents: 399))
        #expect(order.total == Money.usd(cents: 2399))
    }

    @Test func anOrderCanOnlyBePlacedOnce() throws {
        var order = try Order(lines: [line(cents: 1500)], feePolicy: policy)
        try order.place(to: address())

        #expect(order.status == Order.Status.placed)
        #expect(throws: OrderError.alreadyPlaced) {
            try order.place(to: address())
        }
    }

    @Test func addressesMustBeComplete() {
        #expect(throws: AddressError.incomplete) {
            try Address(street: "   ", city: "Beirut")
        }
    }
}
