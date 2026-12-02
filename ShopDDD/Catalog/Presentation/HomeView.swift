import SwiftUI

/// Catalog context · Presentation
/// Display only: renders `HomeViewModel.state` and forwards taps. No logic.
struct HomeView: View {
    @State private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle("Shop")
            .task { await viewModel.load() }
            .overlay(alignment: .bottom) { toastView }
            .animation(.spring, value: viewModel.toast)
            .task(id: viewModel.toast) {
                guard viewModel.toast != nil else { return }
                do {
                    try await Task.sleep(for: .seconds(1.5))
                    viewModel.dismissToast()
                } catch {
                    // A newer toast replaced this one; let its own timer handle it.
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load products", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") { Task { await viewModel.retry() } }
            }
        case .loaded(let rows):
            List(rows) { row in
                ProductRowView(row: row, isAdding: viewModel.addingProductID == row.id) {
                    Task { await viewModel.addToCart(productID: row.id) }
                }
            }
        }
    }

    @ViewBuilder
    private var toastView: some View {
        if let toast = viewModel.toast {
            Text(toast)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.thinMaterial, in: Capsule())
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

private struct ProductRowView: View {
    let row: HomeViewModel.ProductRow
    let isAdding: Bool
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: row.symbolName)
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .frame(width: 48, height: 48)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(row.name).font(.headline)
                Text(row.summary).font(.subheadline).foregroundStyle(.secondary)
                Text(row.price).font(.subheadline.weight(.semibold))
            }

            Spacer()

            Button(action: onAdd) {
                if isAdding {
                    ProgressView()
                } else {
                    Image(systemName: "plus")
                }
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.circle)
            .disabled(isAdding)
            .accessibilityLabel("Add \(row.name) to cart")
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        HomeView(viewModel: AppContainer().makeHomeViewModel())
    }
}
