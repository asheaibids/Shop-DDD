import SwiftUI

/// Top-level navigation: Shop (Catalog context) and Cart (Cart → Ordering contexts).
struct RootView: View {
    let container: AppContainer

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(viewModel: container.makeHomeViewModel())
            }
            .tabItem { Label("Shop", systemImage: "bag") }

            NavigationStack {
                CartView(
                    viewModel: container.makeCartViewModel(),
                    makeCheckoutViewModel: container.makeCheckoutViewModel
                )
            }
            .tabItem { Label("Cart", systemImage: "cart") }
        }
    }
}

#Preview {
    RootView(container: AppContainer())
}
