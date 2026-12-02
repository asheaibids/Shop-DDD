import SwiftUI

/// Cart context · Presentation
struct CartView: View {
    @State private var viewModel: CartViewModel
    @State private var showCheckout = false
    private let makeCheckoutViewModel: @MainActor () -> CheckoutViewModel

    init(viewModel: CartViewModel, makeCheckoutViewModel: @escaping @MainActor () -> CheckoutViewModel) {
        _viewModel = State(initialValue: viewModel)
        self.makeCheckoutViewModel = makeCheckoutViewModel
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.isEmpty {
                ContentUnavailableView(
                    "Your cart is empty",
                    systemImage: "cart",
                    description: Text("Add something from the Shop tab.")
                )
            } else {
                itemList
            }
        }
        .navigationTitle("Cart")
        .task { await viewModel.load() } // runs every time the tab or screen appears
        .navigationDestination(isPresented: $showCheckout) {
            CheckoutView(viewModel: makeCheckoutViewModel())
        }
        .alert("Something went wrong", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var itemList: some View {
        List {
            Section {
                ForEach(viewModel.rows) { row in
                    CartRowView(
                        row: row,
                        onIncrease: { Task { await viewModel.increase(row) } },
                        onDecrease: { Task { await viewModel.decrease(row) } }
                    )
                }
                .onDelete { offsets in
                    let rowsToRemove = offsets.map { viewModel.rows[$0] }
                    Task {
                        for row in rowsToRemove { await viewModel.remove(row) }
                    }
                }
            }

            Section {
                LabeledContent("Items", value: viewModel.itemCount)
                LabeledContent("Subtotal", value: viewModel.subtotal)
                    .fontWeight(.semibold)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                showCheckout = true
            } label: {
                Text("Go to checkout")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
            .background(.bar)
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

private struct CartRowView: View {
    let row: CartViewModel.ItemRow
    let onIncrease: () -> Void
    let onDecrease: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.name).font(.headline)
                Text("\(row.unitPrice) each").font(.caption).foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 10) {
                Button(action: onDecrease) {
                    Image(systemName: row.decreaseRemovesItem ? "trash" : "minus")
                }
                .accessibilityLabel(row.decreaseRemovesItem ? "Remove \(row.name)" : "Decrease quantity")

                Text("\(row.quantity)")
                    .monospacedDigit()
                    .frame(minWidth: 22)

                Button(action: onIncrease) {
                    Image(systemName: "plus")
                }
                .disabled(!row.canIncrease)
                .accessibilityLabel("Increase quantity")
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)

            Text(row.total)
                .font(.subheadline.weight(.semibold))
                .frame(minWidth: 70, alignment: .trailing)
        }
    }
}

#Preview {
    let container = AppContainer()
    return NavigationStack {
        CartView(viewModel: container.makeCartViewModel(),
                 makeCheckoutViewModel: container.makeCheckoutViewModel)
    }
}
