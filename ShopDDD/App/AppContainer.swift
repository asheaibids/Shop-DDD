import Foundation

/// Composition Root
/// The ONE place that knows about concrete implementations. It wires
/// Infrastructure → Use cases → ViewModels. Views never create their own dependencies.
///
/// To use a real backend, swap the in-memory implementations, e.g.:
///   productRepository: APIProductRepository(client: HTTPClient(baseURL: URL(string: "https://api.example.com")!))
@MainActor
final class AppContainer {
    // MARK: Infrastructure
    private let productRepository: any ProductRepository
    private let cartRepository: any CartRepository
    private let orderRepository: any OrderRepository
    private let paymentService: any PaymentService
    private let deliveryFeePolicy: DeliveryFeePolicy

    init(
        productRepository: any ProductRepository = InMemoryProductRepository(),
        cartRepository: any CartRepository = InMemoryCartRepository(),
        orderRepository: any OrderRepository = MockOrderRepository(),
        paymentService: any PaymentService = MockPaymentService(),
        deliveryFeePolicy: DeliveryFeePolicy = DeliveryFeePolicy()
    ) {
        self.productRepository = productRepository
        self.cartRepository = cartRepository
        self.orderRepository = orderRepository
        self.paymentService = paymentService
        self.deliveryFeePolicy = deliveryFeePolicy
    }

    // MARK: Use cases
    private var addToCart: AddToCartUseCase {
        AddToCartUseCase(
            carts: cartRepository,
            pricing: CatalogProductPricing(catalog: productRepository) // Catalog → Cart translation
        )
    }

    // MARK: ViewModels (one factory per screen)
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            getProducts: GetFeaturedProductsUseCase(products: productRepository),
            addToCart: addToCart
        )
    }

    func makeCartViewModel() -> CartViewModel {
        CartViewModel(
            getCart: GetCartUseCase(carts: cartRepository),
            changeQuantity: ChangeQuantityUseCase(carts: cartRepository),
            removeFromCart: RemoveFromCartUseCase(carts: cartRepository)
        )
    }

    func makeCheckoutViewModel() -> CheckoutViewModel {
        CheckoutViewModel(
            prepareCheckout: PrepareCheckoutUseCase(carts: cartRepository, feePolicy: deliveryFeePolicy),
            placeOrder: PlaceOrderUseCase(carts: cartRepository, orders: orderRepository, payments: paymentService)
        )
    }
}
