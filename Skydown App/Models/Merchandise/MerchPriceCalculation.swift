import Foundation

/// EUR / DE / 19% scenario: one item, no discounts. Not an order or tax authority.
enum MerchPriceCalculation {
    struct Quote {
        let productGrossMinor: Int64
        let customerShippingMinor: Int64
        let totalGrossMinor: Int64
        let netRevenueMinor: Int64
        let includedTaxMinor: Int64
        let paymentFeeMinor: Int64
        let economicCostMinor: Int64
        let contributionMinor: Int64
        let requiredBeforeReservesMinor: Int64
        var contributionPercent: Decimal {
            netRevenueMinor > 0 ? Decimal(contributionMinor) * 100 / Decimal(netRevenueMinor) : 0
        }
    }

    static func quote(productGrossMinor: Int64, plan: MerchPricingPlan) -> Quote? {
        guard plan.canCalculate, (0...10_000_000).contains(productGrossMinor) else { return nil }
        let total = productGrossMinor + plan.amount(.customerShipping)
        let net = rounded(Decimal(total) * 100 / 119, mode: .plain)
        let fee = rounded(Decimal(total) * Decimal(plan.amount(.paymentPercent)) / 10_000, mode: .up)
            + plan.amount(.paymentFixed)
        let target = max(plan.amount(.minimumContribution),
                         rounded(Decimal(net) * Decimal(plan.amount(.targetPercent)) / 10_000, mode: .up))
        return Quote(productGrossMinor: productGrossMinor, customerShippingMinor: plan.amount(.customerShipping),
                     totalGrossMinor: total, netRevenueMinor: net, includedTaxMinor: total - net,
                     paymentFeeMinor: fee, economicCostMinor: plan.economicCostMinor,
                     contributionMinor: net - fee - plan.economicCostMinor,
                     requiredBeforeReservesMinor: target + plan.reservesMinor)
    }

    static func minimumProductPrice(plan: MerchPricingPlan, target: Bool) -> Int64? {
        guard plan.canCalculate else { return nil }
        let taxFactor = Decimal(119) / 100
        let feeRate = Decimal(plan.amount(.paymentPercent)) / 10_000
        let targetRate = target ? Decimal(plan.amount(.targetPercent)) / 10_000 : 0
        let fixedGoal = target ? plan.amount(.minimumContribution) : 0
        let amountDenominator = 1 / taxFactor - feeRate
        let marginDenominator = (1 - targetRate) / taxFactor - feeRate
        guard amountDenominator > 0, marginDenominator > 0 else { return nil }
        // Three minor units cover net rounding, fee ceil and target ceil. Do not
        // binary-search rounded cashflows: they can have one-cent downward steps.
        let cost = Decimal(plan.economicCostMinor + plan.amount(.paymentFixed) + 3)
        let requiredTotal = max((cost + Decimal(fixedGoal)) / amountDenominator, cost / marginDenominator)
        let price = max(0, rounded(requiredTotal, mode: .up) - plan.amount(.customerShipping))
        guard let q = quote(productGrossMinor: price, plan: plan),
              q.contributionMinor >= (target ? q.requiredBeforeReservesMinor - plan.reservesMinor : 0) else { return nil }
        return price
    }

    static func suggestedProductPrice(plan: MerchPricingPlan) -> Int64? {
        guard let floor = minimumProductPrice(plan: plan, target: true) else { return nil }
        var candidate = floor / 500 * 500 + 490
        if candidate < floor { candidate += 500 }
        guard let q = quote(productGrossMinor: candidate, plan: plan),
              q.contributionMinor >= q.requiredBeforeReservesMinor - plan.reservesMinor else { return nil }
        return candidate
    }

    private static func rounded(_ value: Decimal, mode: Decimal.RoundingMode) -> Int64 {
        var source = value
        var result = Decimal()
        NSDecimalRound(&result, &source, 0, mode)
        return NSDecimalNumber(decimal: result).int64Value
    }
}
