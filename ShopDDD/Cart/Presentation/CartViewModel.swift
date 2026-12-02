import Foundation
import Observation

/// Cart context · Presentation
/// Doesn't know that "0 removes the item" or that the maximum is 20:
/// it asks the domain (through use cases) and displays the result.
@MainActor
@Observable
final class CartViewModel {
    struct ItemRow: Identifiable, Equatable {
        let id: String
        let name: String
        let unitPrice: String
        let quantity: Int
        let total: String
        let canIncrease: Bool
        let decreaseRemovesItem: Bool
    }

    private(set) var rows: [ItemRow] = []
    private(set) var subtotal = ""
    private(set) var itemCount = ""
    private(set) var isEmpty = true
    private(set) var isLoading = true
    var errorMessage: String?

    private let getCartUseCase: GetCartUseCase
    private let changeQuantityUseCase: ChangeQuantityUseCase
    private let removeFromCartUseCase: RemoveFromCartUseCase

    init(getCart: GetCartUseCase, changeQuantity: ChangeQuantityUseCase, removeFromCart: RemoveFromCartUseCase) {
        self.getCartUseCase = getCart
        self.changeQuantityUseCase = changeQuantity
        self.removeFromCartUseCase = removeFromCart
    }

    func load() async {
        do {
            let cart = try await getCartUseCase.execute()
            render(cart)
        } catch {
            errorMessage = "Couldn't load your cart."
        }
        isLoading = false
    }

    func increase(_ row: ItemRow) async {
        await setQuantity(of: row, to: row.quantity + 1)
    }

    func decrease(_ row: ItemRow) async {
        await setQuantity(of: row, to: row.quantity - 1)
    }

    func remove(_ row: ItemRow) async {
        do {
            let cart = try await removeFromCartUseCase.execute(productID: row.id)
            render(cart)
        } catch {
            errorMessage = "Couldn't remove the item."
        }
    }

    private func setQuantity(of row: ItemRow, to value: Int) async {
        do {
            let cart = try await changeQuantityUseCase.execute(productID: row.id, to: value)
            render(cart)
        } catch QuantityError.outOfRange {
            errorMessage = "You can order up to \(Quantity.allowedRange.upperBound) of each item."
        } catch {
            errorMessage = "Couldn't update your cart."
        }
    }

    private func render(_ cart: Cart) {
        rows = cart.items.map {
            ItemRow(
                id: $0.productID,
                name: $0.name,
                unitPrice: $0.unitPrice.display,
                quantity: $0.quantity.value,
                total: $0.total.display,
                canIncrease: $0.quantity.value < Quantity.allowedRange.upperBound,
                decreaseRemovesItem: $0.quantity.value == Quantity.allowedRange.lowerBound
            )
        }
        subtotal = cart.subtotal.display
        itemCount = "\(cart.itemCount)"
        isEmpty = cart.isEmpty
    }
}
