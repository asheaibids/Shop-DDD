import Foundation

enum CartError: Error, Equatable {
    case outOfStock
    case tooManyItems
    case itemNotFound
    case currencyMismatch
}

/// Cart context · Entity (lives inside the Cart aggregate)
struct CartItem: Identifiable, Equatable, Sendable {
    let productID: String
    let name: String
    /// Price captured when the item was added.
    let unitPrice: Money
    var quantity: Quantity

    var id: String { productID }
    var total: Money { unitPrice.times(quantity.value) }
}

/// Cart context · Aggregate Root
/// All changes to the cart go through these methods, so the business rules
/// can never be bypassed (not by a ViewModel, not by a use case).
struct Cart: Equatable, Sendable {
    static let maxDistinctItems = 30

    let currency: String
    private(set) var items: [CartItem]

    init(currency: String = "USD", items: [CartItem] = []) {
        self.currency = currency
        self.items = items
    }

    var subtotal: Money { items.reduce(Money.zero(currency)) { $0 + $1.total } }
    var itemCount: Int { items.reduce(0) { $0 + $1.quantity.value } }
    var isEmpty: Bool { items.isEmpty }

    /// Rules: only in-stock products, same currency, at most 30 different products,
    /// adding an existing product increases its quantity (still capped by `Quantity`).
    mutating func add(_ product: PricedProduct, quantity: Quantity) throws {
        guard product.isInStock else { throw CartError.outOfStock }
        guard product.price.currency == currency else { throw CartError.currencyMismatch }

        if let index = items.firstIndex(where: { $0.productID == product.id }) {
            items[index].quantity = try Quantity(items[index].quantity.value + quantity.value)
        } else {
            guard items.count < Cart.maxDistinctItems else { throw CartError.tooManyItems }
            items.append(CartItem(productID: product.id, name: product.name,
                                  unitPrice: product.price, quantity: quantity))
        }
    }

    /// Rule: setting the quantity to 0 removes the item.
    mutating func setQuantity(of productID: String, to value: Int) throws {
        guard let index = items.firstIndex(where: { $0.productID == productID }) else {
            throw CartError.itemNotFound
        }
        if value == 0 {
            items.remove(at: index)
        } else {
            items[index].quantity = try Quantity(value)
        }
    }

    mutating func remove(productID: String) {
        items.removeAll { $0.productID == productID }
    }

    mutating func clear() {
        items.removeAll()
    }
}
