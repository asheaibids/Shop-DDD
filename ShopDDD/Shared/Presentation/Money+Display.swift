import Foundation

/// Display formatting is a Presentation concern, so it lives here and not in the Domain.
extension Money {
    var display: String {
        amount.formatted(.currency(code: currency))
    }
}
