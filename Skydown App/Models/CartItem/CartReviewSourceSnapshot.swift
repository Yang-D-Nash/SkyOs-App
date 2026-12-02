import Foundation

/// In-memory equality only. No persistence, provider IO or authorization of prices/payments.
struct CartReviewSourceSnapshot<Commerce: Equatable, Payments: Equatable>: Equatable {
    let selection: Data
    let form: [String]
    let commerce: Commerce
    let payments: Payments
    let flags: [Bool]

    func matches(_ current: Self?) -> Bool { current == self }
}
