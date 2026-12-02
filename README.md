# ShopDDD

A small SwiftUI shop app (Home → Cart → Checkout) built with **Domain-Driven Design + MVVM + Clean Architecture layers**.

## Run it
1. Open `ShopDDD.xcodeproj` (Xcode 16 or later).
2. Choose an iPhone simulator and press **⌘R**.
3. Press **⌘U** to run the unit tests.

It runs entirely on in-memory sample data. No backend is needed.

## Structure: one folder per bounded context

```
ShopDDD/
├── App/            Composition root (AppContainer), app entry, tabs
├── Shared/         Shared kernel: Money, Quantity, Address
├── Catalog/        HOME page:      browse products
├── Cart/           CART page:      add / change / remove items
└── Ordering/       CHECKOUT page:  turn the cart into an order, pay
```

Each context has the same four layers:

| Layer | Contains | Depends on |
|---|---|---|
| `Domain/` | Entities, value objects, aggregates, business rules, repository **protocols** | nothing (pure Swift) |
| `Application/` | Use cases that orchestrate the steps | Domain |
| `Infrastructure/` | Repository implementations (in-memory, API), adapters between contexts | Domain |
| `Presentation/` | SwiftUI Views + `@Observable` ViewModels | Application, Domain |

## Where to look

| Concept | File |
|---|---|
| Value object | `Shared/Domain/Money.swift`, `Quantity.swift`, `Address.swift` |
| Aggregate root with rules | `Cart/Domain/Cart.swift`, `Ordering/Domain/Order.swift` |
| Domain service | `Ordering/Domain/DeliveryFeePolicy.swift` |
| Port to another context | `Cart/Domain/CartPorts.swift` (`ProductPricing`) |
| Anti-corruption layer | `Cart/Infrastructure/CatalogProductPricing.swift` |
| Translation between contexts | `Ordering/Application/CheckoutUseCases.swift` (CartItem → OrderLine) |
| Composition root / DI | `App/AppContainer.swift` |

## Business rules to try in the simulator
- A sold-out product (Truffle Fries) is hidden from Home.
- Adding the same product again increases its quantity. The maximum is 20 per item.
- Reducing a quantity to 0 removes the item.
- The order minimum is $10 before delivery (try checking out with only a coffee).
- Delivery is free from $50, otherwise $3.99.

## Connecting a real backend
Change the defaults in `AppContainer`. For example, use `APIProductRepository(client: HTTPClient(baseURL: ...))`
instead of `InMemoryProductRepository()`. Nothing else in the app needs to change.

## CI/CD
Every pull request runs SwiftLint and the unit tests on GitHub Actions. A ruleset makes both
checks required before anything can merge into `main`. Tagged releases go to TestFlight through Fastlane.
Step-by-step setup: **[docs/CI-CD.md](docs/CI-CD.md)**.

## Notes
- The project uses Xcode's synchronized folders: any file you add inside `ShopDDD/` or `ShopDDDTests/` in Finder is picked up automatically.
- The contexts are folders in one target to keep things simple. In a larger app, each context would become its own Swift Package. The layers are already separated, so that's a mechanical move.
- The bundle identifier is `com.example.ShopDDD`. To run on a real device, set your Team under *Signing & Capabilities*.
