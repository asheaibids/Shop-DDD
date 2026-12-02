import Foundation
import Observation

/// Catalog context · Presentation
/// Turns domain data into display data and screen state. Holds no business rules.
/// It imports Observation, not SwiftUI, so it can be unit-tested without any UI.
@MainActor
@Observable
final class HomeViewModel {
    struct ProductRow: Identifiable, Equatable {
        let id: String
        let name: String
        let summary: String
        let price: String
        let symbolName: String
    }

    enum State: Equatable {
        case loading
        case loaded([ProductRow])
        case failed(String)
    }

    private(set) var state: State = .loading
    private(set) var toast: String?
    private(set) var addingProductID: String?

    private let getProductsUseCase: GetFeaturedProductsUseCase
    private let addToCartUseCase: AddToCartUseCase

    init(getProducts: GetFeaturedProductsUseCase, addToCart: AddToCartUseCase) {
        self.getProductsUseCase = getProducts
        self.addToCartUseCase = addToCart
    }

    func load() async {
        do {
            let products = try await getProductsUseCase.execute()
            state = .loaded(products.map {
                ProductRow(id: $0.id, name: $0.name, summary: $0.summary,
                           price: $0.price.display, symbolName: $0.symbolName)
            })
        } catch is CancellationError {
            // The screen went away while loading; nothing to show.
        } catch {
            if case .loaded = state { return } // keep showing what we already have
            state = .failed("Please check your connection and try again.")
        }
    }

    func retry() async {
        state = .loading
        await load()
    }

    func addToCart(productID: String) async {
        addingProductID = productID
        defer { addingProductID = nil }

        do {
            let cart = try await addToCartUseCase.execute(productID: productID)
            toast = "Added to cart · \(cart.itemCount) item\(cart.itemCount == 1 ? "" : "s")"
        } catch CartError.outOfStock {
            toast = "Sorry, this just sold out."
        } catch CartError.tooManyItems {
            toast = "Your cart is full."
        } catch QuantityError.outOfRange {
            toast = "You can order up to \(Quantity.allowedRange.upperBound) of each item."
        } catch {
            toast = "Couldn't add the item. Please try again."
        }
    }

    func dismissToast() {
        toast = nil
    }
}
