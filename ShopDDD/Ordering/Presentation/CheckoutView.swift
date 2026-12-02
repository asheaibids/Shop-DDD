import SwiftUI

/// Ordering context · Presentation
struct CheckoutView: View {
    @State private var viewModel: CheckoutViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: CheckoutViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView()
            case .unavailable(let message):
                ContentUnavailableView(
                    "Checkout unavailable",
                    systemImage: "cart.badge.questionmark",
                    description: Text(message)
                )
            case .placed(let confirmation):
                ContentUnavailableView {
                    Label("Order placed!", systemImage: "checkmark.circle.fill")
                } description: {
                    Text("Your confirmation number is \(confirmation).")
                } actions: {
                    Button("Done") { dismiss() }
                        .buttonStyle(.borderedProminent)
                }
            case .ready, .placing:
                checkoutForm
            }
        }
        .navigationTitle("Checkout")
        .navigationBarBackButtonHidden(viewModel.isPlaced)
        .task { await viewModel.load() }
        .alert("Can't place order", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var checkoutForm: some View {
        Form {
            Section("Items") {
                ForEach(viewModel.lines) { line in
                    LabeledContent(line.title, value: line.total)
                }
            }

            Section {
                LabeledContent("Subtotal", value: viewModel.subtotal)
                LabeledContent("Delivery", value: viewModel.deliveryFee)
                LabeledContent("Total", value: viewModel.total)
                    .fontWeight(.bold)
            } footer: {
                if let hint = viewModel.minimumHint {
                    Text(hint).foregroundStyle(.red)
                }
            }

            Section("Delivery address") {
                TextField("Street", text: $viewModel.street)
                    .textContentType(.fullStreetAddress)
                TextField("City", text: $viewModel.city)
                    .textContentType(.addressCity)
            }

            Section {
                Button {
                    Task { await viewModel.placeOrder() }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.state == .placing {
                            ProgressView()
                        } else {
                            Text("Place order · \(viewModel.total)").bold()
                        }
                        Spacer()
                    }
                }
                .disabled(!viewModel.canPlaceOrder)
            }
        }
        .disabled(viewModel.state == .placing)
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

#Preview {
    NavigationStack {
        CheckoutView(viewModel: AppContainer().makeCheckoutViewModel())
    }
}
