import SwiftUI
import PhotosUI

struct MerchProductEditor: View {
    @Environment(\.dismiss) private var dismiss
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
                Section("Piece") {
                    TextField("Name", text: $draft.name)
                    TextField("Beschreibung", text: $draft.description, axis: .vertical).lineLimit(3...8)
                    TextField("Kundenpreis brutto (inkl. MwSt.)", text: $priceText).keyboardType(.decimalPad)
                    TextField("Währung", text: $draft.currency).textInputAutocapitalization(.characters)
                    TextField("SKU", text: Binding(get: { draft.sku ?? "" }, set: { draft.sku = $0 }))
                    TextField("Badge", text: $draft.customBadge)
                    Stepper("Sortierung: \(draft.sortOrder)", value: $draft.sortOrder, in: 0...10_000)
                    TextField("Position", value: $draft.sortOrder, format: .number)
                        .keyboardType(.numberPad)
                    Text("Kleine Zahl = weiter vorne. Featured-Pieces stehen vor anderen Pieces.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Kategorie") {
                    Picker("Kategorie", selection: $draft.categoryId) {
                        Text("Ohne Kategorie").tag("")
                        ForEach(categories) { Text($0.name).tag($0.id) }
                    }
                    TextField("Collab-Partner", text: $draft.collabPartner)
                }

                Section("Bilder") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(isUploadingImage ? "Bild wird hochgeladen …" : "Bild aus Fotos hinzufügen", systemImage: "photo.badge.plus")
                    }
                    .disabled(isUploadingImage || isSaving || draft.isLegacyShopifyImport)
                    ForEach(Array(editorImageURLs.enumerated()), id: \.offset) { index, url in
                        HStack {
                            MerchAdminImage(urlString: url).frame(width: 56, height: 64)
                            VStack(alignment: .leading) {
                                Text(index == 0 ? "Titelbild" : "Bild \(index + 1)").font(.caption)
                                if index > 0 || !draft.customImageOverride.trimmedAdmin.isEmpty {
                                    Button("Als Titelbild") {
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
                            .accessibilityLabel("Bild \(index + 1) aus Piece entfernen")
                        }
                        .disabled(isUploadingImage || isSaving)
                    }
                    Text("Bilder werden beim Hinzufügen hochgeladen. Sichtbar im Shop wird die Änderung erst nach dem Speichern. Nicht gespeicherte Uploads können im Speicher verbleiben.")
                        .font(.caption).foregroundStyle(.secondary)
                    if let firstImage = imageURLsText.components(separatedBy: .newlines).map(\.trimmedAdmin).first(where: { !$0.isEmpty }) {
                        MerchAdminImage(urlString: firstImage).frame(height: 220)
                    }
                    TextField("Eine URL pro Zeile", text: $imageURLsText, axis: .vertical).lineLimit(3...10)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("Die erste URL ist das Titelbild. Weitere URLs erscheinen als zusätzliche Produktbilder.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Veröffentlichung") {
                    if publicationDraft.adminPublicationIssues.isEmpty {
                        Label("Lokale Basisangaben vollständig", systemImage: "checkmark.circle")
                            .foregroundStyle(.green)
                    } else {
                        ForEach(publicationDraft.adminPublicationIssues, id: \.self) { issue in
                            Label(issue, systemImage: "exclamationmark.circle")
                                .font(.caption).foregroundStyle(.orange)
                        }
                    }
                    if !draft.categoryId.isEmpty {
                        if let category = categories.first(where: { $0.id == draft.categoryId }) {
                            if !category.isVisibleInApp {
                                Label("Die Kategorie ist ausgeblendet; Kunden sehen dieses Piece nicht.", systemImage: "eye.slash")
                                    .font(.caption).foregroundStyle(.orange)
                            }
                        } else {
                            Label("Die zugeordnete Kategorie fehlt. Bitte neu zuordnen.", systemImage: "exclamationmark.triangle")
                                .font(.caption).foregroundStyle(.orange)
                        }
                    }
                    Text("Diese Prüfung bestätigt weder Lieferfähigkeit noch Zahlung, Steuerkonfiguration oder fertige POD-Anbindung.")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("Ausgeblendet = Entwurf. Sichtbar und verkäuflich = Verkaufsangebot. Speichern wirkt direkt auf den Katalog; die POD-Automatisierung ist noch nicht verfügbar.")
                        .font(.caption).foregroundStyle(.secondary)
                    Toggle("In der App sichtbar", isOn: $draft.isVisibleInApp)
                    Toggle("Verkäuflich", isOn: $draft.availableForSale)
                    Toggle("Verfügbar", isOn: $draft.available)
                    Toggle("Featured", isOn: $draft.featured)
                }

                Section("Fulfillment & Kalkulation") {
                    Picker("Abwicklung", selection: $draft.fulfillmentProvider) {
                        Text("Manuell").tag("manual")
                        Text("POD – noch nicht verfügbar").tag("podpartner")
                    }
                    if draft.fulfillmentProvider == "podpartner" {
                        Text("Die direkte Lieferantenanbindung ist noch nicht freigegeben. Dieses Piece nicht zum Verkauf veröffentlichen.")
                            .font(.caption).foregroundStyle(.orange)
                    }
                    TextField("Stückkosten (netto)", text: $costText).keyboardType(.decimalPad)
                    TextField("Mindest-Deckungsbeitrag je Stück", text: $minimumProfitText).keyboardType(.decimalPad)
                    TextField("Kostenwährung", text: $draft.costCurrency).textInputAutocapitalization(.characters)
                    Toggle("Bestand überwachen", isOn: $draft.trackInventory)
                    if draft.trackInventory {
                        TextField("Bestand", text: $stockText).keyboardType(.numberPad)
                    }
                    if parsedCost == nil {
                        Label("Ohne Stückkosten kann der Margenschutz nicht sicher rechnen.", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption).foregroundStyle(.orange)
                    }
                }

                Section("Interne Preisvorschau · Deutschland, 19 %") {
                    if draft.currency.uppercased() == "EUR", let gross = parsedPrice {
                        let grossCents = (gross * 100).rounded()
                        let netCents = (grossCents / 1.19).rounded()
                        LabeledContent("Kundenpreis brutto", value: (grossCents / 100).formatted(.currency(code: "EUR")))
                        LabeledContent("Darin Umsatzsteuer (19 %)", value: ((grossCents - netCents) / 100).formatted(.currency(code: "EUR")))
                        LabeledContent("Erlös netto", value: (netCents / 100).formatted(.currency(code: "EUR")))
                        if let cost = parsedCost, draft.costCurrency.uppercased() == "EUR" {
                            let remaining = (netCents - (cost * 100).rounded()) / 100
                            LabeledContent("Nach Stückkosten, vor weiteren Kosten", value: remaining.formatted(.currency(code: "EUR")))
                            if remaining <= 0 {
                                Label("Bereits ohne Versand und Gebühren kein positiver Beitrag.", systemImage: "exclamationmark.triangle.fill")
                                    .font(.caption).foregroundStyle(.orange)
                            }
                        } else {
                            Label("Stückkosten fehlen oder Kostenwährung weicht ab. Keine belastbare Marge berechenbar.", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption).foregroundStyle(.orange)
                        }
                    } else {
                        Text("Für diese Vorschau einen gültigen EUR-Bruttopreis angeben.")
                            .foregroundStyle(.secondary)
                    }
                    Text("Planungsbeispiel für ein Stück zum Basispreis bei deutschem Verkauf mit 19 % Umsatzsteuer. Varianten, Rabatte, Kundenversand, Lieferantenversand, Zahlungsgebühren, Einfuhrkosten, Erstattungen und weitere Betriebskosten sind hier noch nicht eingerechnet. Keine Gewinn- oder Steuerabrechnung und keine Änderung der Checkout-Steuerkonfiguration.")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("Stückkosten sind deine wirtschaftlichen Kosten: abziehbare Vorsteuer nicht als Kosten zählen, nicht abziehbare Steuern und Abgaben dagegen berücksichtigen. Maßgeblich sind die tatsächlichen Lieferantenbelege.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Varianten") {
                    ForEach($draft.variants) { $variant in
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Titel", text: $variant.title)
                            HStack {
                                TextField("Größe", text: Binding(get: { variant.size ?? "" }, set: { variant.size = $0 }))
                                TextField("Farbe", text: Binding(get: { variant.color ?? "" }, set: { variant.color = $0 }))
                            }
                            HStack {
                                TextField("Bruttopreis", text: Binding(
                                    get: { variantPriceTexts[variant.id] ?? variant.price.adminDecimal },
                                    set: { variantPriceTexts[variant.id] = $0 }
                                )).keyboardType(.decimalPad)
                                TextField("Stückkosten", text: Binding(
                                    get: { variantCostTexts[variant.id] ?? variant.unitCost?.adminDecimal ?? "" },
                                    set: { variantCostTexts[variant.id] = $0 }
                                )).keyboardType(.decimalPad)
                            }
                            if draft.trackInventory {
                                TextField("Variantenbestand", text: Binding(
                                    get: { variantStockTexts[variant.id] ?? variant.stockQuantity.map(String.init) ?? "" },
                                    set: { variantStockTexts[variant.id] = $0 }
                                )).keyboardType(.numberPad)
                            }
                            TextField("SKU", text: Binding(get: { variant.sku ?? "" }, set: { variant.sku = $0 }))
                            Toggle("Verkäuflich", isOn: $variant.availableForSale)
                            Button("Variante entfernen", role: .destructive) {
                                draft.variants.removeAll { $0.id == variant.id }
                            }
                        }
                    }
                    Button("Variante hinzufügen") {
                        draft.variants.append(MerchandiseVariant(title: "", price: parsedPrice ?? draft.price, currency: draft.currency, availableForSale: false))
                    }
                    Text("Jede Größe/Farbe erhält eine eigene Variante und SKU. Neue Varianten starten nicht verkäuflich. Leere Variantenkosten verwenden bei der Kalkulation die Basis-Stückkosten. Bei Bestandsüberwachung muss jeder Variantenbestand ausdrücklich angegeben werden; 0 bedeutet ausverkauft.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(draft.name.isEmpty ? "Neues Piece" : draft.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    MerchEditorDiscardButton(hasChanges: hasUnsavedChanges, isBusy: isUploadingImage || isSaving) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Speichert …" : "Speichern") { save() }
                        .disabled(isSaving || isUploadingImage || draft.name.trimmedAdmin.isEmpty || parsedPrice == nil)
                }
            }
            .alert("Speichern fehlgeschlagen", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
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

    private var editorImageURLs: [String] {
        imageURLsText.components(separatedBy: .newlines).map(\.trimmedAdmin).filter { !$0.isEmpty }
    }

    private var editSnapshot: [String] {
        [MerchEditorSnapshot.encoded(draft), imageURLsText, priceText, costText,
         minimumProfitText, stockText, MerchEditorSnapshot.encoded(variantPriceTexts),
         MerchEditorSnapshot.encoded(variantCostTexts), MerchEditorSnapshot.encoded(variantStockTexts)]
    }

    private var hasUnsavedChanges: Bool {
        initialSnapshot.map { $0 != editSnapshot } ?? false
    }

    private var publicationDraft: MerchandiseItem {
        var product = draft
        product.price = parsedPrice ?? .nan
        product.unitCost = parsedCost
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
        isUploadingImage = true
        Task { @MainActor in
            defer { isUploadingImage = false; selectedPhoto = nil }
            do {
                let url = try await MerchAdminPhotoUpload.upload(photo)
                imageURLsText = ([imageURLsText.trimmedAdmin, url.absoluteString].filter { !$0.isEmpty }).joined(separator: "\n")
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private var parsedPrice: Double? { priceText.adminDouble.flatMap { $0.isFinite && $0 >= 0 ? $0 : nil } }
    private var parsedCost: Double? { costText.adminDouble.flatMap { $0.isFinite && $0 >= 0 ? $0 : nil } }

    private func save() {
        guard let price = parsedPrice else { return }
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
            product.unitCost = parsedCost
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
