import Foundation
import Observation

/// Ordering context · Presentation
@MainActor
@Observable
final class CheckoutViewModel {
    enum State: Equatable {
        case loading
        case ready
        case placing
        case placed(confirmation: String)
        case unavailable(String)
    }

    struct LineRow: Identifiable, Equatable {
        let id: String
        let title: String
        let total: String
    }

    private(set) var state: State = .loading
    private(set) var lines: [LineRow] = []
    private(set) var subtotal = ""
    private(set) var deliveryFee = ""
    private(set) var total = ""
    private(set) var minimumHint: String?

    // Form input
    var street = ""
    var city = ""
    var errorMessage: String?

    private var draft: Order?
    private let prepareCheckoutUseCase: PrepareCheckoutUseCase
    private let placeOrderUseCase: PlaceOrderUseCase

    init(prepareCheckout: PrepareCheckoutUseCase, placeOrder: PlaceOrderUseCase) {
        self.prepareCheckoutUseCase = prepareCheckout
        self.placeOrderUseCase = placeOrder
    }

    var canPlaceOrder: Bool {
        state == .ready && (draft?.meetsMinimum ?? false)
    }

    var isPlaced: Bool {
        if case .placed = state { return true }
        return false
    }

    func load() async {
        guard state == .loading else { return } // don't rebuild after the order was placed
        do {
            let order = try await prepareCheckoutUseCase.execute()
            draft = order
            lines = order.lines.map {
                LineRow(id: $0.productID, title: "\($0.quantity) × \($0.name)", total: $0.total.display)
            }
            subtotal = order.subtotal.display
            deliveryFee = order.deliveryFee.amount == 0 ? "Free" : order.deliveryFee.display
            total = order.total.display
            minimumHint = order.amountMissingForMinimum.map { missing in
                let minimum = Money(amount: Order.minimumSubtotal, currency: order.currency)
                return "Add \(missing.display) more to reach the \(minimum.display) minimum order."
            }
            state = .ready
        } catch OrderError.emptyCart {
            state = .unavailable("Your cart is empty.")
        } catch {
            state = .unavailable("Couldn't load checkout. Please try again.")
        }
    }

    func placeOrder() async {
        guard let draft, state == .ready else { return }

        let address: Address
        do {
            address = try Address(street: street, city: city)
        } catch {
            errorMessage = "Please enter your street and city."
            return
        }

        state = .placing
        do {
            let confirmation = try await placeOrderUseCase.execute(draft, deliveryTo: address)
            state = .placed(confirmation: confirmation)
        } catch OrderError.belowMinimum {
            state = .ready
            errorMessage = minimumHint ?? "Your order hasn't reached the minimum."
        } catch PaymentError.declined {
            state = .ready
            errorMessage = "Your payment was declined. Please try another card."
        } catch {
            state = .ready
            errorMessage = "Something went wrong. Please try again."
        }
    }
}
