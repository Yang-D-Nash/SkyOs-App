import Combine
import Foundation

@MainActor
final class ProductionCalculatorViewModel: ObservableObject {
    let clientSegments: [ProductionClientSegment]
    private let allProjectTypes: [ProductionProjectKind]
    let extras: [ProductionExtraOption]
    let shootDayRange: ClosedRange<Int>
    private let dayRateOverride: Int?

    @Published var currentStep: ProductionCalculatorStep
    @Published var selectedClientSegment: ProductionClientSegment?
    @Published var selectedProjectType: ProductionProjectKind?
    @Published var shootDays: Int
    @Published var selectedExtraIDs: Set<ProductionExtraOption.ID>

    init(
        clientSegments: [ProductionClientSegment] = ProductionCalculatorCatalog.clientSegments,
        projectTypes: [ProductionProjectKind] = ProductionCalculatorCatalog.projectTypes,
        extras: [ProductionExtraOption] = ProductionCalculatorCatalog.extras,
        shootDayRange: ClosedRange<Int> = 1...10,
        dayRate: Int? = nil,
        initialClientSegment: ProductionClientSegment? = nil,
        initialProjectType: ProductionProjectKind? = nil,
        initialShootDays: Int = 1,
        initialSelectedExtraIDs: Set<ProductionExtraOption.ID> = []
    ) {
        self.clientSegments = clientSegments
        allProjectTypes = projectTypes
        self.extras = extras
        self.shootDayRange = shootDayRange
        dayRateOverride = dayRate
        currentStep = .clientSegment
        selectedClientSegment = initialClientSegment ?? initialProjectType?.segment
        selectedProjectType = initialProjectType
        shootDays = min(max(initialShootDays, shootDayRange.lowerBound), shootDayRange.upperBound)
        selectedExtraIDs = initialSelectedExtraIDs
    }

    var progress: Double {
        Double(currentStep.rawValue + 1) / Double(ProductionCalculatorStep.allCases.count)
    }

    var stepLabel: String {
        "\(currentStep.rawValue + 1) / \(ProductionCalculatorStep.allCases.count)"
    }

    var canAdvance: Bool {
        switch currentStep {
        case .clientSegment:
            return selectedClientSegment != nil
        case .projectType:
            return selectedProjectType != nil
        case .shootDays, .extras, .result:
            return true
        }
    }

    var projectTypes: [ProductionProjectKind] {
        guard let selectedClientSegment else { return [] }
        return allProjectTypes.filter { $0.segment == selectedClientSegment }
    }

    var dayRate: Int {
        dayRateOverride ?? selectedClientSegment?.dayRate ?? ProductionCalculatorCatalog.dayRate
    }

    var selectedExtras: [ProductionExtraOption] {
        extras.filter { selectedExtraIDs.contains($0.id) }
    }

    var basePrice: Int {
        selectedProjectType?.basePrice ?? 0
    }

    var shootDaysPrice: Int {
        shootDays * dayRate
    }

    var extrasPrice: Int {
        selectedExtras.reduce(0) { $0 + $1.price }
    }

    /// Central quote formula: base price + shoot days + selected extras.
    var totalPrice: Int {
        basePrice + shootDaysPrice + extrasPrice
    }

    var quoteBreakdown: [ProductionQuoteLine] {
        var lines: [ProductionQuoteLine] = []

        if let selectedProjectType {
            lines.append(
                ProductionQuoteLine(
                    id: "base",
                    title: selectedProjectType.title,
                    detail: "\(selectedProjectType.segment.badge)-Basisproduktion · \(ProductionPricingDisclosure.vatIncludedShort)",
                    amount: selectedProjectType.basePrice,
                    kind: .base
                )
            )
        }

        lines.append(
            ProductionQuoteLine(
                id: "shoot-days",
                title: "\(shootDays) Drehtag\(shootDays == 1 ? "" : "e")",
                detail: "\(ProductionPriceFormatter.euro(dayRate)) brutto pro Drehtag",
                amount: shootDaysPrice,
                kind: .shootDays
            )
        )

        for extra in selectedExtras {
            lines.append(
                ProductionQuoteLine(
                    id: "extra-\(extra.id)",
                    title: extra.title,
                    detail: extra.detail,
                    amount: extra.price,
                    kind: .extra
                )
            )
        }

        return lines
    }

    var leadDraft: ProductionCalculatorLeadDraft? {
        guard let selectedClientSegment, let selectedProjectType else { return nil }
        return ProductionCalculatorLeadDraft(
            clientSegment: selectedClientSegment,
            projectType: selectedProjectType,
            shootDays: shootDays,
            dayRate: dayRate,
            selectedExtras: selectedExtras,
            totalPrice: totalPrice,
            breakdown: quoteBreakdown
        )
    }

    func selectClientSegment(_ segment: ProductionClientSegment) {
        selectedClientSegment = segment
        if selectedProjectType?.segment != segment {
            selectedProjectType = nil
        }
    }

    func selectProjectType(_ projectType: ProductionProjectKind) {
        guard selectedClientSegment == nil || selectedClientSegment == projectType.segment else { return }
        if selectedClientSegment == nil {
            selectedClientSegment = projectType.segment
        }
        selectedProjectType = projectType
    }

    func setShootDays(_ days: Int) {
        shootDays = min(max(days, shootDayRange.lowerBound), shootDayRange.upperBound)
    }

    func toggleExtra(_ extra: ProductionExtraOption) {
        if selectedExtraIDs.contains(extra.id) {
            selectedExtraIDs.remove(extra.id)
        } else {
            selectedExtraIDs.insert(extra.id)
        }
    }

    func isSelected(_ extra: ProductionExtraOption) -> Bool {
        selectedExtraIDs.contains(extra.id)
    }

    func advance() {
        guard canAdvance else { return }
        guard let nextStep = ProductionCalculatorStep(rawValue: currentStep.rawValue + 1) else { return }
        currentStep = nextStep
    }

    func retreat() {
        guard let previousStep = ProductionCalculatorStep(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = previousStep
    }

    func reset() {
        currentStep = .clientSegment
        selectedClientSegment = nil
        selectedProjectType = nil
        shootDays = shootDayRange.lowerBound
        selectedExtraIDs = []
    }
}
