import SwiftUI

@main
struct ShopDDDApp: App {
    private let container: AppContainer

    init() {
        container = AppContainer()
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }
}
