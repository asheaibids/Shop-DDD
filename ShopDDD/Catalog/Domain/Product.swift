import Foundation

/// Catalog context · Entity
/// What a product means *in the catalog*: something to browse and display.
/// The Cart and Ordering contexts have their own, smaller models of a product.
struct Product: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let summary: String
    let price: Money
    /// SF Symbol name, so the demo needs no image assets.
    let symbolName: String
    let stock: Int

    /// Business rule: a product can be sold only while it has stock.
    var isInStock: Bool { stock > 0 }
}

enum CatalogError: Error, Equatable {
    case productNotFound
}
