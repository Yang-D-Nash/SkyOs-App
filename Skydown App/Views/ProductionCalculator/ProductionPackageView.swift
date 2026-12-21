import SwiftUI

struct ProductionPackageView: View {
    var initialPackageID: String? = nil
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var catalog = ProductionPackageCatalog.load()
    @State private var remote: Bool?
    @State private var selected: ProductionPackageCatalog.Package?
    @State private var fields: [String: String] = [:]
    @State private var review = false
    @State private var appliedInitialPackage = false
    @State private var unavailableInitialPackage = false
    @State private var draftPackageID: String?
    @State private var replacementPackage: ProductionPackageCatalog.Package?
    @State private var confirmExit = false
    @StateObject private var store = ProductionPackageInquiryStore()

    private var keys: [String] {
        ["project", "deliverables", "date"] + (remote == true
            ? ["rawMinutes", "cameraCount"] : ["location", "participants"])
    }

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            LazyVStack(alignment: .leading, spacing: SkydownLayout.screenHorizontalPadding) {
                if let catalog {
                    if let receipt = store.receipt {
                        SkydownStatePanel(
                            title: AppLocalized.text("production_calculator.production_calculator.request_sent", fallback: "Anfrage gesendet"),
                            message: "SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.",
                            colorScheme: colorScheme, tone: .success
                        ).id("production.receipt")
                        Text(receipt.requestID).font(.inter(.caption)).textSelection(.enabled)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        SkydownBrandActionButton(title: "Zur Paketübersicht", systemImage: "chevron.backward",
                                                 accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                                 role: .muted) { resetSelection() }
                    } else if let selected {
                        packageCard(selected).id("production.form")
                        form(catalog)
                    } else {
                        ProductionPackageHero(colorScheme: colorScheme).id("production.overview")
                        if unavailableInitialPackage {
                            Text("Dieses Paket ist nicht im aktuellen Katalog. Wähle eine verfügbare Leistung.")
                                .font(.inter(.subheadline))
                        }
                        routes
                        Text(catalog.hinweis).font(.inter(.footnote))
                        if let remote {
                            ForEach(catalog.bereiche.filter { $0.bereich == (remote ? "Auf Distanz" : "Vor Ort") },
                                    id: \.gruppe) { group in
                                // SKYDOWN Deep: slate group label, numbered shots.
                                Text(group.gruppe.uppercased()).font(AppTypography.heroEyebrow).tracking(3)
                                    .foregroundStyle(AppColors.accent(for: colorScheme))
                                    .padding(.top, SkydownLayout.stackSpacingCompact)
                                    .accessibilityAddTraits(.isHeader)
                                ForEach(Array(group.pakete.enumerated()), id: \.element.id) { index, package in
                                    packageCard(package, shot: index + 1) { choosePackage(package) }
                                        .id("production.package.\(package.id)")
                                }
                            }
                            DisclosureGroup(AppLocalized.text("production_calculator.production_package.what_the_package_doesn", fallback: "Was im Paket nicht enthalten ist")) {
                                ForEach(catalog.inJedemPaket, id: \.titel) { condition in
                                    VStack(alignment: .leading) {
                                        Text(condition.titel).bold()
                                        Text(condition.text)
                                    }.padding(.vertical, 6)
                                }
                            }
                        }
                    }
                } else {
                    SkydownStatePanel(title: "Paketkatalog konnte nicht geladen werden",
                                      message: "Es wurde nichts gesendet. Gehe zurück und öffne die Seite erneut.",
                                      colorScheme: colorScheme, tone: .error)
                }
                Image("SkydownBrandLogo").resizable().scaledToFit()
                    .frame(width: 92, height: 35).accessibilityLabel("SKYDOWN")
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }.padding(SkydownLayout.screenHorizontalPadding).frame(maxWidth: 700)
        }
        .onChange(of: selected?.id) { previous, current in
            if current != nil { proxy.scrollTo("production.form", anchor: .top) }
            else if let previous { proxy.scrollTo("production.package.\(previous)", anchor: .top) }
        }
        .onChange(of: review) { _, isReview in
            if isReview { proxy.scrollTo("production.review", anchor: .top) }
        }
        .onChange(of: store.receipt?.requestID) { _, receipt in
            if receipt != nil { proxy.scrollTo("production.receipt", anchor: .top) }
        }
        }
        .background { SkydownScreenBackground(colorScheme: colorScheme) }
        .foregroundStyle(AppColors.text(for: colorScheme))
        .tint(AppColors.accent(for: colorScheme))
        .navigationTitle("SKYDOWN")
        .toolbar {
            if selected != nil && store.receipt == nil {
                ToolbarItem(placement: .topBarLeading) {
                    Button(review ? "Angaben ändern" : "Pakete", systemImage: "chevron.backward") {
                        if review { review = false } else { selected = nil }
                    }
                    .disabled(store.sending)
                }
            }
            if selected == nil || store.receipt != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(AppLocalized.text("common.close", fallback: "Schließen")) {
                        if (hasDraft || store.hasAttempt) && store.receipt == nil { confirmExit = true }
                        else { dismiss() }
                    }
                    .disabled(store.sending)
                }
            }
        }
        .onAppear {
            store.observeAccounts { resetSelection() }
            if !appliedInitialPackage, let initialPackageID {
                appliedInitialPackage = true
                if let group = catalog?.bereiche.first(where: { $0.pakete.contains { $0.id == initialPackageID } }),
                   let package = group.pakete.first(where: { $0.id == initialPackageID }) {
                    remote = group.bereich == "Auf Distanz"
                    choosePackage(package)
                } else {
                    unavailableInitialPackage = true
                }
            }
        }
        // No reset here: onDisappear also fires on a tab switch. Popping the screen discards its state anyway.
        .onDisappear { store.stopObserving() }
        .interactiveDismissDisabled(store.receipt == nil && (selected != nil || hasDraft || store.hasAttempt))
        .navigationBarBackButtonHidden(store.sending || (store.receipt == nil && (selected != nil || hasDraft || store.hasAttempt)))
        .alert("Paket wechseln?", isPresented: Binding(
            get: { replacementPackage != nil }, set: { if !$0 { replacementPackage = nil } })) {
            Button("Entwurf verwerfen und wechseln", role: .destructive) {
                if let replacementPackage { selectPackage(replacementPackage) }
                replacementPackage = nil
            }
            Button("Behalten", role: .cancel) { replacementPackage = nil }
        } message: {
            Text(store.hasAttempt
                ? "Der Versand des bisherigen Entwurfs ist nicht bestätigt. Beim Wechsel kannst du ihn hier nicht mehr mit derselben Vorgangs-ID prüfen."
                : "Deine Angaben bleiben beim bisherigen Paket und werden beim Wechsel verworfen.")
        }
        .confirmationDialog("Anfrage verlassen?", isPresented: $confirmExit, titleVisibility: .visible) {
            Button("Entwurf verwerfen und schließen", role: .destructive) { resetSelection(); dismiss() }
            Button("Behalten", role: .cancel) {}
        } message: {
            Text(store.hasAttempt
                ? "Der Versand ist nicht bestätigt. Wenn du jetzt schließt, kannst du diesen Versuch hier nicht erneut prüfen."
                : "Beim Schließen wird der Entwurf verworfen.")
        }
    }

    private var routes: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach([false, true], id: \.self) { value in
                SkydownChoiceCard(title: value ? "Schnitt & Grading" : "Dreh vor Ort",
                                  subtitle: value ? "Ich habe schon Material." : "Ich brauche jemanden, der filmt.",
                                  isSelected: remote == value, colorScheme: colorScheme) { remote = value }
            }
        }
    }

    private func packageCard(_ package: ProductionPackageCatalog.Package, shot: Int? = nil,
                             select: (() -> Void)? = nil) -> some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            if let shot {
                Text(String(format: "SH %02d", shot)).font(AppTypography.sectionEyebrow).tracking(2)
                    .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
            }
            Text(package.name).font(AppTypography.cardTitle).accessibilityAddTraits(.isHeader)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    packagePrice(package)
                }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 3) {
                    packagePrice(package)
                }.fixedSize(horizontal: false, vertical: true)
            }
            if package.preis != nil && !package.steuer.isEmpty {
                Text(package.steuer)
                    .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(AppLocalized.text("production_calculator.production_package.you_get", fallback: "Du bekommst")).bold()
                Text(package.lieferung)
            }
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text("Korrekturen: \(package.korrekturen == "–" ? "wird im konkreten Angebot festgelegt" : package.korrekturen)")
                if select == nil {
                    Text(AppLocalized.text("production_calculator.production_package.scope", fallback: "Umfang")).bold()
                    Text(package.umfang)
                    if !package.hinweis.isEmpty { Text(package.hinweis).font(.inter(.footnote)) }
                }
            }.foregroundStyle(AppColors.secondaryText(for: colorScheme))
            if let select {
                SkydownBrandActionButton(title: "Anfragen", accent: AppColors.accent(for: colorScheme),
                                         colorScheme: colorScheme, action: select)
                    .accessibilityLabel("Anfragen: \(package.name)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SkydownLayout.panelPadding)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
    }

    @ViewBuilder
    private func packagePrice(_ package: ProductionPackageCatalog.Package) -> some View {
        if package.ab && package.preis != nil {
            Text(AppLocalized.text("production_calculator.production_package.from", fallback: "ab"))
                .italic().font(.inter(.caption))
        }
        Text(package.amount).font(AppTypography.figure)
    }

    private func form(_ catalog: ProductionPackageCatalog) -> some View {
        let labels = catalog.anfrage.immer + (remote == true ? catalog.anfrage.aufDistanz : catalog.anfrage.vorOrt)
        let values = fields.mapValues { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return VStack(alignment: .leading, spacing: 12) {
            Text(review ? "Angaben prüfen" : "Unverbindliche Anfrage").font(AppTypography.workspaceTitle)
                .fixedSize(horizontal: false, vertical: true)
                .id("production.review")
            if !review { Text(catalog.hinweis).font(.inter(.footnote)) }
            ForEach(Array(zip(keys, labels)), id: \.0) { key, label in
                VStack(alignment: .leading, spacing: 5) {
                    if review {
                        Text(label).bold()
                        Text(values[key] ?? "")
                    } else {
                        let number = ["rawMinutes", "cameraCount"].contains(key)
                        let value = values[key, default: ""]
                        SkydownTextInput(title: label,
                                         text: Binding(get: { fields[key] ?? "" }, set: { fields[key] = $0 }),
                                         colorScheme: colorScheme, placeholder: "",
                                         keyboardType: number ? .numberPad : .default,
                                         errorMessage: value.isEmpty ? nil : ProductionPackageCatalog.Inquiry.fieldError(key, value),
                                         axis: number ? .horizontal : .vertical,
                                         visibleLines: number ? 1...1 : 1...4)
                    }
                }
            }
            if review {
                Text(catalog.hinweis).font(.inter(.footnote))
                SkydownBrandActionButton(title: "Unverbindlich anfragen", systemImage: "paperplane.fill",
                                         accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                         isEnabled: !store.sending, isLoading: store.sending) {
                    guard let selected else { return }
                    Task { await store.submit(package: selected.id, version: catalog.stand, fields: values) }
                }
                if store.sending {
                    SkydownStatePanel(title: "Anfrage wird gesendet", message: "",
                                      colorScheme: colorScheme, isLoading: true)
                }
                if let error = store.error {
                    SkydownStatePanel(title: "Anfrage nicht bestätigt", message: error,
                                      colorScheme: colorScheme, tone: .error)
                }
                SkydownBrandActionButton(title: "Angaben ändern", accent: AppColors.accent(for: colorScheme),
                                         colorScheme: colorScheme, role: .muted, isEnabled: !store.sending) { review = false }
            } else {
                SkydownBrandActionButton(title: "Angaben prüfen", accent: AppColors.accent(for: colorScheme),
                                         colorScheme: colorScheme,
                                         isEnabled: keys.count == labels.count && !keys.contains {
                                             ProductionPackageCatalog.Inquiry.fieldError($0, values[$0, default: ""]) != nil
                                         }) { review = true }
                SkydownBrandActionButton(title: "Zur Paketübersicht", systemImage: "chevron.backward",
                                         accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                         role: .muted) { selected = nil }
            }
        }
    }

    private func resetSelection() {
        selected = nil
        draftPackageID = nil
        replacementPackage = nil
        confirmExit = false
        fields = [:]
        review = false
        store.resetDraft()
    }

    private var hasDraft: Bool { fields.values.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } }

    private func choosePackage(_ package: ProductionPackageCatalog.Package) {
        if draftPackageID != nil, draftPackageID != package.id, hasDraft || store.hasAttempt {
            replacementPackage = package
        } else {
            selectPackage(package)
        }
    }

    private func selectPackage(_ package: ProductionPackageCatalog.Package) {
        if draftPackageID != package.id { resetSelection() }
        draftPackageID = package.id
        selected = package
    }
}
