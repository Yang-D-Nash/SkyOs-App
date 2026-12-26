import SwiftUI
import PhotosUI
import UIKit

struct MerchProductEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var draft: MerchandiseItem
    @State private var imageURLsText: String
    @State private var priceText: String
    @State private var costText: String
    @State private var minimumProfitText: String
    @State private var stockText: String
    @State private var variantPriceTexts: [String: String] = [:]
    @State private var variantCostTexts: [String: String] = [:]
    @State private var variantStockTexts: [String: String] = [:]
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isUploadingImage = false
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var initialSnapshot: [String]?
    @State private var editorArea: MerchEditorArea = .piece
    @State private var showsPrivateCosts = false
    let categories: [MerchandiseCategory]
    let onSave: (MerchandiseItem) async throws -> Void

    init(product: MerchandiseItem, categories: [MerchandiseCategory], onSave: @escaping (MerchandiseItem) async throws -> Void) {
        _draft = State(initialValue: product)
        _imageURLsText = State(initialValue: product.imageURLs.joined(separator: "\n"))
        _priceText = State(initialValue: product.price.adminDecimal)
        _costText = State(initialValue: product.unitCost?.adminDecimal ?? "")
        _minimumProfitText = State(initialValue: product.minimumProfitAmount?.adminDecimal ?? "")
        _stockText = State(initialValue: product.stockQuantity.map(String.init) ?? "")
        self.categories = categories
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                if hasUnsavedChanges && !isSaving && !isUploadingImage {
                    SkydownStatePanel(title: "Entwurf geändert", message: "Deine Änderungen sind noch nicht gespeichert. Bereits gestartete Bilduploads sind davon getrennt.",
                        colorScheme: colorScheme, tone: .warning)
                }
                SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                SkydownWorkspaceHeader(section: "Shop · \(editorArea.rawValue)", title: editorArea == .pricing ? "Preise & private Kosten" : "Piece bearbeiten",
                    message: "Texte, Bilder und Varianten vorbereiten. Prüfe Preise und Verkaufsfreigaben bewusst vor dem Speichern.",
                    colorScheme: colorScheme, world: .shop)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                if editorArea == .piece {
                Section(AppLocalized.text("shop.merch_product_editor.piece", fallback: "Piece")) {
                    SkydownTextInput(title: "Name", text: $draft.name, colorScheme: colorScheme, placeholder: "Name", showsKeyboardDone: false)
                    SkydownTextInput(title: "Beschreibung", text: $draft.description, colorScheme: colorScheme, placeholder: "Beschreibung", axis: .vertical, visibleLines: 3...8, showsKeyboardDone: false)
                    SkydownTextInput(title: "Kundenpreis brutto (inkl. MwSt.)", text: $priceText, colorScheme: colorScheme, placeholder: "0,00", keyboardType: .decimalPad, errorMessage: priceText.adminMoneyInputError, showsKeyboardDone: false)
                    SkydownTextInput(title: "Währung", text: $draft.currency, colorScheme: colorScheme, placeholder: "EUR", keyboardType: .asciiCapable, capitalization: .characters, showsKeyboardDone: false)
                    SkydownTextInput(title: "SKU", text: Binding(get: { draft.sku ?? "" }, set: { draft.sku = $0 }), colorScheme: colorScheme, placeholder: "SKU", keyboardType: .asciiCapable, showsKeyboardDone: false)
                    SkydownTextInput(title: "Badge", text: $draft.customBadge, colorScheme: colorScheme, placeholder: "Badge", showsKeyboardDone: false)
                    Stepper(AppLocalized.format("shop.merch_category_editor.sort_order", fallback: "Sortierung: %@", "\(draft.sortOrder)"), value: $draft.sortOrder, in: 0...10_000)
                    TextField(AppLocalized.text("shop.merch_product_editor.position", fallback: "Position"), value: $draft.sortOrder, format: .number)
                        .keyboardType(.numberPad)
                    Text(AppLocalized.text("shop.merch_product_editor.smaller_number_further_up", fallback: "Kleine Zahl = weiter vorne. Featured-Pieces stehen vor anderen Pieces."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                }
                }

                if editorArea == .pricing, let proposal = retailPriceProposal {
                    MerchRetailPriceProposalSection(proposal: proposal, variantCount: draft.variants.count) {
                        guard retailPriceProposal == proposal else { return }
                        priceText = proposal.amountText
                        for variant in draft.variants {
                            variantPriceTexts[variant.id] = proposal.amountText
                        }
                        if draft.pricingPlan != nil { draft.pricingPlan?.assumptionsReviewed = false }
                    }
                }

                if editorArea == .piece {
                Section(AppLocalized.text("video.catalog.category", fallback: "Kategorie")) {
                    Picker(AppLocalized.text("video.catalog.category", fallback: "Kategorie"), selection: $draft.categoryId) {
                        Text(AppLocalized.text("shop.merch_catalog_admin.no_category", fallback: "Ohne Kategorie")).tag("")
                        ForEach(categories) { Text($0.name).tag($0.id) }
                    }
                    SkydownTextInput(title: "Collab-Partner", text: $draft.collabPartner, colorScheme: colorScheme, placeholder: "Collab-Partner", showsKeyboardDone: false)
                }
                }

                if editorArea == .images {
                Section(AppLocalized.text("profile.images", fallback: "Bilder")) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(isUploadingImage ? "Bild wird hochgeladen …" : "Bild aus Fotos hinzufügen", systemImage: "photo.badge.plus")
                    }
                    .disabled(isUploadingImage || isSaving || draft.isLegacyShopifyImport)
                    ForEach(Array(editorImageURLs.enumerated()), id: \.offset) { index, url in
                        HStack {
                            MerchAdminImage(urlString: url).frame(width: 56, height: 64).accessibilityHidden(true)
                            VStack(alignment: .leading) {
                                Text(MerchAdminImage.label(at: index)).font(.inter(.caption))
                                if index > 0 || !draft.customImageOverride.trimmedAdmin.isEmpty {
                                    Button(AppLocalized.text("shop.merch_product_editor.set_as_cover_image", fallback: "Als Titelbild")) {
                                        var images = editorImageURLs
                                        let chosen = images.remove(at: index)
                                        images.insert(chosen, at: 0)
                                        imageURLsText = images.joined(separator: "\n")
                                        draft.customImageOverride = ""
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            Spacer()
                            Button(role: .destructive) {
                                var images = editorImageURLs
                                images.remove(at: index)
                                imageURLsText = images.joined(separator: "\n")
                                if draft.customImageOverride == url { draft.customImageOverride = "" }
                            } label: { Image(systemName: "minus.circle") }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(AppLocalized.format("shop.merch_product_editor.remove_image_from_piece", fallback: "Bild %@ aus Piece entfernen", "\(index + 1)"))
                        }
                        .disabled(isUploadingImage || isSaving)
                    }
                    Text(AppLocalized.text("shop.merch_product_editor.images_are_uploaded_when", fallback: "Bilder werden beim Hinzufügen hochgeladen. Sichtbar im Shop wird die Änderung erst nach dem Speichern. Nicht gespeicherte Uploads können im Speicher verbleiben."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    if let firstImage = imageURLsText.components(separatedBy: .newlines).map(\.trimmedAdmin).first(where: { !$0.isEmpty }) {
                        MerchAdminImage(urlString: firstImage, imageLabel: MerchAdminImage.coverLabel).frame(height: 220)
                    }
                    SkydownTextInput(title: "Bild-URLs", text: $imageURLsText, colorScheme: colorScheme, placeholder: "Eine URL pro Zeile", keyboardType: .URL, axis: .vertical, visibleLines: 3...10, showsKeyboardDone: false)
                    Text(AppLocalized.text("shop.merch_product_editor.the_first_url_is", fallback: "Die erste URL ist das Titelbild. Weitere URLs erscheinen als zusätzliche Produktbilder."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                }
                }

                if editorArea == .publication {
                Section(AppLocalized.text("shop.merch_product_editor.publishing", fallback: "Veröffentlichung")) {
                    SkydownStatusCard(
                        title: publicationDraft.adminPublicationIssues.isEmpty ? "Lokale Basisangaben vollständig" : "Angaben vor Veröffentlichung prüfen",
                        message: "Diese Prüfung bestätigt weder Lieferfähigkeit noch Zahlung, Steuerkonfiguration oder fertige POD-Anbindung.",
                        systemImage: publicationDraft.adminPublicationIssues.isEmpty ? "checkmark.circle" : "exclamationmark.circle",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        details: publicationDraft.adminPublicationIssues
                    )
                    if !draft.categoryId.isEmpty {
                        if let category = categories.first(where: { $0.id == draft.categoryId }) {
                            if !category.isVisibleInApp {
                                Label(AppLocalized.text("shop.merch_product_editor.the_category_is_hidden", fallback: "Die Kategorie ist ausgeblendet; Kunden sehen dieses Piece nicht."), systemImage: "eye.slash")
                                    .font(.inter(.caption)).foregroundStyle(.orange)
                            }
                        } else {
                            Label(AppLocalized.text("shop.merch_product_editor.the_assigned_category_is", fallback: "Die zugeordnete Kategorie fehlt. Bitte neu zuordnen."), systemImage: "exclamationmark.triangle")
                                .font(.inter(.caption)).foregroundStyle(.orange)
                        }
                    }
                    Text(AppLocalized.text("shop.merch_product_editor.hidden_draft_visible_and", fallback: "Ausgeblendet = Entwurf. Sichtbar und verkäuflich = Verkaufsangebot. Speichern wirkt direkt auf den Katalog; die POD-Automatisierung ist noch nicht verfügbar."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    SkydownToggleRow(title: "In der App sichtbar", isOn: $draft.isVisibleInApp, colorScheme: colorScheme)
                    SkydownToggleRow(title: "Verkäuflich", isOn: $draft.availableForSale, colorScheme: colorScheme)
                    SkydownToggleRow(title: "Verfügbar", isOn: $draft.available, colorScheme: colorScheme)
                    SkydownToggleRow(title: "Featured", isOn: $draft.featured, colorScheme: colorScheme)
                }
                }

                if editorArea == .pricing {
                Section(AppLocalized.text("shop.merch_product_editor.fulfillment_calculation", fallback: "Fulfillment & Kalkulation")) {
                    if let reference = draft.costReference, !reference.isEmpty {
                        Text(reference).font(.inter(.caption)).foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }
                    Picker(AppLocalized.text("shop.manual_merch_order_card.fulfillment", fallback: "Abwicklung"), selection: $draft.fulfillmentProvider) {
                        Text(AppLocalized.text("shop.merch_product_editor.manual", fallback: "Manuell")).tag("manual")
                        Text(AppLocalized.text("shop.merch_product_editor.pod_not_available_yet", fallback: "POD – noch nicht verfügbar")).tag("podpartner")
                    }
                    if draft.fulfillmentProvider == "podpartner" {
                        Text(AppLocalized.text("shop.merch_product_editor.the_direct_supplier_connection", fallback: "Die direkte Lieferantenanbindung ist noch nicht freigegeben. Dieses Piece nicht zum Verkauf veröffentlichen."))
                            .font(.inter(.caption)).foregroundStyle(.orange)
                    }
                    DisclosureGroup(AppLocalized.text("shop.merch_product_editor.private_base_costs_optional", fallback: "Private Basiskosten (optional)"), isExpanded: $showsPrivateCosts) {
                        SkydownTextInput(title: "Stückkosten (netto)", text: $costText, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: costText.adminMoneyInputError, showsKeyboardDone: false)
                        SkydownTextInput(title: "Mindest-Deckungsbeitrag je Stück", text: $minimumProfitText, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: minimumProfitText.adminMoneyInputError, showsKeyboardDone: false)
                        SkydownTextInput(title: "Kostenwährung", text: $draft.costCurrency, colorScheme: colorScheme, placeholder: "EUR", keyboardType: .asciiCapable, capitalization: .characters, showsKeyboardDone: false)
                    }
                    SkydownToggleRow(title: "Bestand überwachen", isOn: $draft.trackInventory, colorScheme: colorScheme)
                    if draft.trackInventory {
                        SkydownTextInput(title: "Bestand", text: $stockText, colorScheme: colorScheme, placeholder: "Bestand", keyboardType: .numberPad, errorMessage: stockText.adminStockInputError, showsKeyboardDone: false)
                    }
                    if costText.adminNonNegativeAmount == nil {
                        Label(AppLocalized.text("shop.merch_product_editor.without_unit_costs_margin", fallback: "Ohne Stückkosten kann der Margenschutz nicht sicher rechnen."), systemImage: "exclamationmark.triangle.fill")
                            .font(.inter(.caption)).foregroundStyle(.orange)
                    }
                }

                Section(AppLocalized.text("shop.merch_product_editor.internal_price_preview_germany", fallback: "Interne Preisvorschau · Deutschland, 19 %")) {
                    if draft.currency.uppercased() == "EUR", let gross = priceText.adminNonNegativeAmount {
                        let grossCents = (gross * 100).rounded()
                        let netCents = (grossCents / 1.19).rounded()
                        LabeledContent(AppLocalized.text("shop.merch_product_editor.customer_price_gross", fallback: "Kundenpreis brutto"), value: (grossCents / 100).formatted(.currency(code: "EUR")))
                        LabeledContent(AppLocalized.text("shop.merch_product_editor.including_vat_19", fallback: "Darin Umsatzsteuer (19 %)"), value: ((grossCents - netCents) / 100).formatted(.currency(code: "EUR")))
                        LabeledContent(AppLocalized.text("shop.merch_product_editor.net_revenue", fallback: "Erlös netto"), value: (netCents / 100).formatted(.currency(code: "EUR")))
                        if let cost = costText.adminNonNegativeAmount, draft.costCurrency.uppercased() == "EUR" {
                            let remaining = (netCents - (cost * 100).rounded()) / 100
                            LabeledContent(AppLocalized.text("shop.merch_product_editor.after_unit_costs_before", fallback: "Nach Stückkosten, vor weiteren Kosten"), value: remaining.formatted(.currency(code: "EUR")))
                            if remaining <= 0 {
                                Label(AppLocalized.text("shop.merch_product_editor.no_positive_contribution_even", fallback: "Bereits ohne Versand und Gebühren kein positiver Beitrag."), systemImage: "exclamationmark.triangle.fill")
                                    .font(.inter(.caption)).foregroundStyle(.orange)
                            }
                        } else {
                            Label(AppLocalized.text("shop.merch_product_editor.unit_costs_are_missing", fallback: "Stückkosten fehlen oder Kostenwährung weicht ab. Keine belastbare Marge berechenbar."), systemImage: "exclamationmark.triangle.fill")
                                .font(.inter(.caption)).foregroundStyle(.orange)
                        }
                    } else {
                        Text(AppLocalized.text("shop.merch_product_editor.enter_a_valid_gross", fallback: "Für diese Vorschau einen gültigen EUR-Bruttopreis angeben."))
                            .foregroundStyle(.secondary)
                    }
                    Text(AppLocalized.text("shop.merch_product_editor.planning_example_for_one", fallback: "Planungsbeispiel für ein Stück zum Basispreis bei deutschem Verkauf mit 19 % Umsatzsteuer. Varianten, Rabatte, Kundenversand, Lieferantenversand, Zahlungsgebühren, Einfuhrkosten, Erstattungen und weitere Betriebskosten sind hier noch nicht eingerechnet. Keine Gewinn- oder Steuerabrechnung und keine Änderung der Checkout-Steuerkonfiguration."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    Text(AppLocalized.text("shop.merch_product_editor.unit_costs_are_your", fallback: "Stückkosten sind deine wirtschaftlichen Kosten: abziehbare Vorsteuer nicht als Kosten zählen, nicht abziehbare Steuern und Abgaben dagegen berücksichtigen. Maßgeblich sind die tatsächlichen Lieferantenbelege."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                }

                MerchPricingPlanner(plan: $draft.pricingPlan,
                                    isEuro: draft.currency.uppercased() == "EUR" && draft.costCurrency.uppercased() == "EUR") { price, cost, minimum in
                    priceText = MerchPricingPlan.text(minor: price)
                    costText = MerchPricingPlan.text(minor: cost)
                    minimumProfitText = MerchPricingPlan.text(minor: minimum)
                    for variant in draft.variants {
                        variantPriceTexts[variant.id] = MerchPricingPlan.text(minor: price)
                        variantCostTexts[variant.id] = MerchPricingPlan.text(minor: cost)
                    }
                }
                .disabled(isSaving || draft.isLegacyShopifyImport)
                }

                if editorArea == .sizes {
                MerchSizeGuideEditor(guide: $draft.sizeGuide)
                    .disabled(isSaving || draft.isLegacyShopifyImport)
                }

                if editorArea == .variants {
                MerchVariantReleaseSection(product: publicationDraft, onEnable: {
                    for index in draft.variants.indices { draft.variants[index].availableForSale = true }
                }, onDisable: {
                    for index in draft.variants.indices { draft.variants[index].availableForSale = false }
                })
                if draft.id == "catalog-main-full-zip", draft.variants.isEmpty,
                   draft.currency.trimmedAdmin.uppercased() == "EUR",
                   !draft.isVisibleInApp, !draft.available, !draft.availableForSale, !draft.isArchived,
                   let guide = draft.sizeGuide, guide.isValid {
                    Section(AppLocalized.text("shop.merch_product_editor.complete_full_zip", fallback: "Full-Zip vervollständigen")) {
                        Text(AppLocalized.text("shop.merch_product_editor.light_grey_grey_blue", fallback: "Hellgrau, Graublau und Rot · Größen aus der hinterlegten Tabelle · 89,90 € brutto. Neue Varianten bleiben bis zur Verkaufsfreigabe gesperrt."))
                            .font(.inter(.caption)).foregroundStyle(.secondary)
                        Button(AppLocalized.text("shop.merch_product_editor.prepare_three_colorways_and", fallback: "Drei Colorways und Größen vorbereiten")) {
                            guard let piece = MerchCollectionSeed.pieces.first(where: { $0.id == draft.id }),
                                  draft.variants.isEmpty else { return }
                            draft.variants = piece.draftVariants(sizeGuide: guide)
                            priceText = "89.90"
                            for variant in draft.variants { variantPriceTexts[variant.id] = "89.90" }
                        }
                    }
                }
                Section(AppLocalized.text("shop.merch_product_editor.variants", fallback: "Varianten")) {
                    ForEach($draft.variants) { $variant in
                        DisclosureGroup {
                        MerchVariantEditor(
                            variant: $variant,
                            priceText: Binding(
                                get: { variantPriceTexts[variant.id] ?? variant.price.adminDecimal },
                                set: { variantPriceTexts[variant.id] = $0 }
                            ),
                            costText: Binding(
                                get: { variantCostTexts[variant.id] ?? variant.unitCost?.adminDecimal ?? "" },
                                set: { variantCostTexts[variant.id] = $0 }
                            ),
                            stockText: Binding(
                                get: { variantStockTexts[variant.id] ?? variant.stockQuantity.map(String.init) ?? "" },
                                set: { variantStockTexts[variant.id] = $0 }
                            ),
                            tracksInventory: draft.trackInventory,
                            colorScheme: colorScheme,
                            onRemove: { draft.variants.removeAll { $0.id == variant.id } }
                        )
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(variant.title.isEmpty ? "Neue Variante" : variant.title)
                                    .font(.inter(.body).weight(.semibold))
                                Text(variant.availableForSale ? "Verkäuflich" : "Gesperrt")
                                    .font(.inter(.caption)).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    Button(AppLocalized.text("shop.merch_product_editor.add_variant", fallback: "Variante hinzufügen")) {
                        draft.variants.append(MerchandiseVariant(title: "", price: priceText.adminNonNegativeAmount ?? draft.price, currency: draft.currency, availableForSale: false))
                    }
                    Text(AppLocalized.text("shop.merch_product_editor.each_size_color_gets", fallback: "Jede Größe/Farbe erhält eine eigene Variante und SKU. Neue Varianten starten nicht verkäuflich. Leere Variantenkosten verwenden bei der Kalkulation die Basis-Stückkosten. Bei Bestandsüberwachung muss jeder Variantenbestand ausdrücklich angegeben werden; 0 bedeutet ausverkauft."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                }
                }
            }
            .id(editorArea)
            .disabled(isSaving || isUploadingImage)
            .safeAreaInset(edge: .top, spacing: 0) {
                MerchEditorAreaPicker(selection: $editorArea, variantCount: draft.variants.count)
                    .disabled(isSaving || isUploadingImage)
            }
            .scrollDismissesKeyboard(.interactively)
            .skydownKeyboardDismissToolbar()
            .safeAreaInset(edge: .bottom) {
                if isSaving || isUploadingImage {
                    SkydownStatePanel(title: isSaving ? "Piece wird gespeichert" : "Bild wird hochgeladen",
                        message: "Bitte warte auf die Rückmeldung. Der Entwurf bleibt bis dahin geöffnet.",
                        colorScheme: colorScheme, isLoading: true)
                        .padding(.horizontal)
                }
            }
            .navigationTitle(draft.name.isEmpty ? "Neues Piece" : draft.name)
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .shop))
            .skydownNavigationChrome(colorScheme: colorScheme)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    MerchEditorDiscardButton(hasChanges: hasUnsavedChanges, isBusy: isUploadingImage || isSaving) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    SkydownToolbarAction(
                        title: AppLocalized.text("common.save", fallback: "Speichern"), systemImage: "checkmark",
                        isEnabled: !isSaving && !isUploadingImage && !draft.name.trimmedAdmin.isEmpty && priceText.adminNonNegativeAmount != nil,
                        isLoading: isSaving, prefersIconOnly: true,
                        action: save
                    )
                }
            }
            .alert(AppLocalized.text("shop.merch_category_editor.saving_failed", fallback: "Speichern fehlgeschlagen"), isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage ?? "Unbekannter Fehler") }
            .onChange(of: selectedPhoto) { _, photo in
                guard let photo else { return }
                uploadPhoto(photo)
            }
            .onAppear { if initialSnapshot == nil { initialSnapshot = editSnapshot } }
            .interactiveDismissDisabled(isUploadingImage || isSaving || hasUnsavedChanges)
        }
    }

    private var retailPriceProposal: MerchRetailPriceProposal? {
        guard !draft.isLegacyShopifyImport, !draft.isArchived,
              !draft.isVisibleInApp, !draft.available, !draft.availableForSale,
              draft.variants.allSatisfy({ !$0.availableForSale }) else { return nil }
        return MerchRetailPriceProposal.catalog(productID: draft.id, currency: draft.currency)
    }

    private var editorImageURLs: [String] {
        imageURLsText.components(separatedBy: .newlines).map(\.trimmedAdmin).filter { !$0.isEmpty }
    }

    private var editSnapshot: [String] {
        [MerchEditorSnapshot.encoded(draft), MerchEditorSnapshot.encoded(draft.pricingPlan), imageURLsText, priceText, costText,
         minimumProfitText, stockText, MerchEditorSnapshot.encoded(variantPriceTexts),
         MerchEditorSnapshot.encoded(variantCostTexts), MerchEditorSnapshot.encoded(variantStockTexts)]
    }

    private var hasUnsavedChanges: Bool {
        initialSnapshot.map { $0 != editSnapshot } ?? false
    }

    private var publicationDraft: MerchandiseItem {
        var product = draft
        product.price = priceText.adminNonNegativeAmount ?? .nan
        product.unitCost = costText.adminNonNegativeAmount
        product.minimumProfitAmount = minimumProfitText.adminDouble
        product.imageURLs = editorImageURLs
        product.stockQuantity = Int(stockText.trimmedAdmin)
        product.variants = draft.variants.map { original in
            var variant = original
            variant.price = variantPriceTexts[variant.id]?.adminDouble ?? (variantPriceTexts[variant.id] == nil ? variant.price : .nan)
            if let text = variantCostTexts[variant.id] { variant.unitCost = text.adminDouble }
            if let text = variantStockTexts[variant.id] { variant.stockQuantity = Int(text.trimmedAdmin) }
            return variant
        }
        return product
    }

    private func uploadPhoto(_ photo: PhotosPickerItem) {
        guard !isUploadingImage, !isSaving else { return }
        let ownerRevision = OwnerSessionContext.revision
        let originalImages = imageURLsText
        isUploadingImage = true
        Task { @MainActor in
            defer { isUploadingImage = false; selectedPhoto = nil }
            do {
                let url = try await MerchAdminPhotoUpload.upload(photo)
                guard !Task.isCancelled, ownerRevision == OwnerSessionContext.revision, originalImages == imageURLsText else { return }
                imageURLsText = ([imageURLsText.trimmedAdmin, url.absoluteString].filter { !$0.isEmpty }).joined(separator: "\n")
            } catch {
                if ownerRevision == OwnerSessionContext.revision { errorMessage = error.localizedDescription }
            }
        }
    }


    private func save() {
        guard !isSaving, !isUploadingImage, let price = priceText.adminNonNegativeAmount else { return }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        let optionalMoney = [costText, minimumProfitText]
        guard optionalMoney.allSatisfy({ $0.trimmedAdmin.isEmpty || ($0.adminDouble.map { $0.isFinite && $0 >= 0 } == true) }),
              stockText.trimmedAdmin.isEmpty || (Int(stockText.trimmedAdmin).map { $0 >= 0 } == true) else {
            errorMessage = "Bitte Kosten, Mindest-Deckungsbeitrag und Bestand prüfen. Unbekannt = leer; bekannte Nullwerte ausdrücklich als 0 angeben."
            return
        }
        var validatedVariants = draft.variants
        for index in validatedVariants.indices {
            let variant = validatedVariants[index]
            let priceValue = variantPriceTexts[variant.id] ?? variant.price.adminDecimal
            let costValue = variantCostTexts[variant.id] ?? variant.unitCost?.adminDecimal ?? ""
            let stockValue = variantStockTexts[variant.id] ?? variant.stockQuantity.map(String.init) ?? ""
            guard let variantPrice = priceValue.adminDouble, variantPrice.isFinite, variantPrice >= 0,
                  costValue.trimmedAdmin.isEmpty || (costValue.adminDouble.map { $0.isFinite && $0 >= 0 } == true),
                  stockValue.trimmedAdmin.isEmpty || (Int(stockValue.trimmedAdmin).map { $0 >= 0 } == true),
                  !draft.trackInventory || !stockValue.trimmedAdmin.isEmpty else {
                errorMessage = "Bitte Preis, Kosten und Bestand der Variante \(index + 1) prüfen. Bei Bestandsüberwachung ist ein Bestand erforderlich."
                return
            }
            validatedVariants[index].price = variantPrice
            validatedVariants[index].unitCost = costValue.trimmedAdmin.isEmpty ? nil : costValue.adminDouble
            validatedVariants[index].stockQuantity = stockValue.trimmedAdmin.isEmpty ? nil : Int(stockValue.trimmedAdmin)
            validatedVariants[index].currency = draft.currency.trimmedAdmin.uppercased()
        }
        if draft.trackInventory && validatedVariants.isEmpty && stockText.trimmedAdmin.isEmpty {
            errorMessage = "Bei Bestandsüberwachung bitte einen Bestand angeben."
            return
        }
        isSaving = true
        Task {
            var product = draft
            product.variants = validatedVariants
            product.price = price
            product.unitCost = costText.adminNonNegativeAmount
            product.minimumProfitAmount = minimumProfitText.adminDouble
            product.stockQuantity = Int(stockText.trimmedAdmin)
            product.imageURLs = imageURLsText.components(separatedBy: .newlines).map(\.trimmedAdmin).filter { !$0.isEmpty }
            if let category = categories.first(where: { $0.id == product.categoryId }) {
                product.category = category.name
            } else if product.categoryId.isEmpty {
                product.category = ""
            }
            do { try await onSave(product); dismiss() }
            catch { errorMessage = error.localizedDescription; isSaving = false }
        }
    }
}
