import Foundation

/// Catalog context · Infrastructure
/// Example of a real backend implementation. Not used by default:
/// to switch, change `productRepository` in `AppContainer`.
struct APIProductRepository: ProductRepository {
    let client: HTTPClient

    func featuredProducts() async throws -> [Product] {
        let dtos: [ProductDTO] = try await client.get("products/featured")
        return dtos.map { $0.toDomain() }
    }

    func product(id: String) async throws -> Product {
        let dto: ProductDTO = try await client.get("products/\(id)")
        return dto.toDomain()
    }
}

/// The API's JSON shape. It never leaves Infrastructure: it is mapped to the domain `Product`.
struct ProductDTO: Decodable, Sendable {
    let id: String
    let title: String
    let description: String
    let priceCents: Int
    let currency: String
    let stock: Int

    enum CodingKeys: String, CodingKey {
        case id, title, description, currency, stock
        case priceCents = "price_cents"
    }

    func toDomain() -> Product {
        Product(
            id: id,
            name: title,
            summary: description,
            price: Money(amount: Decimal(priceCents) / 100, currency: currency),
            symbolName: "shippingbox",
            stock: stock
        )
    }
}

/// Minimal HTTP client used by API repositories.
struct HTTPClient: Sendable {
    let baseURL: URL

    func get<T: Decodable>(_ path: String) async throws -> T {
        let (data, response) = try await URLSession.shared.data(from: baseURL.appending(path: path))
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
