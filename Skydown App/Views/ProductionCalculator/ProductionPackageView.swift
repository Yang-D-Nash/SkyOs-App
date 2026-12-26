import SwiftUI

struct ProductionPackageView: View {
    var initialPackageID: String? = nil
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale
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
    private var copy: ProductionPackageCopy { .init(locale: locale) }

    private var keys: [String] {
        ["project", "deliverables", "date"] + (remote == true
            ? ["rawMinutes", "cameraCount"] : ["location", "participants"])
    }

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            LazyVStack(alignment: .leading, spacing: SkydownLayout.screenHorizontalPadding) {
                if let catalog, catalog.stand == copy.version {
                    if let receipt = store.receipt {
                        SkydownStatePanel(
                            title: copy["sent"],
                            message: copy["receiptBody"],
                            colorScheme: colorScheme, tone: .success
                        ).id("production.receipt")
                        Text(copy.format("reference", receipt.requestID)).font(.inter(.caption)).textSelection(.enabled)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        SkydownBrandActionButton(title: copy["overview"], systemImage: "chevron.backward",
                                                 accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                                 role: .muted) { resetSelection() }
                    } else if let selected {
                        packageCard(selected).id("production.form")
                        form(catalog)
                    } else {
                        ProductionPackageHero(colorScheme: colorScheme, copy: copy).id("production.overview")
                        if unavailableInitialPackage {
                            Text(copy["unavailable"])
                                .font(.inter(.subheadline))
                        }
                        routes
                        Text(copy["notice"]).font(.inter(.footnote))
                        if let remote {
                            ForEach(catalog.bereiche.filter { $0.bereich == (remote ? "Auf Distanz" : "Vor Ort") },
                                    id: \.gruppe) { group in
                                // SKYDOWN Deep: slate group label, numbered shots.
                                Text(copy["group." + (group.pakete.first?.id ?? "")].uppercased(with: copy.locale))
                                    .font(AppTypography.heroEyebrow).tracking(3)
                                    .foregroundStyle(AppColors.accent(for: colorScheme))
                                    .padding(.top, SkydownLayout.stackSpacingCompact)
                                    .accessibilityAddTraits(.isHeader)
                                ForEach(Array(group.pakete.enumerated()), id: \.element.id) { index, package in
                                    packageCard(package, shot: index + 1) { choosePackage(package) }
                                        .id("production.package.\(package.id)")
                                }
                            }
                            DisclosureGroup(copy["conditions"]) {
                                ForEach(catalog.inJedemPaket.indices, id: \.self) { index in
                                    VStack(alignment: .leading) {
                                        Text(copy["condition.\(index).title"]).bold()
                                        Text(copy["condition.\(index).body"])
                                    }.padding(.vertical, 6)
                                }
                            }
                        }
                    }
                } else {
                    SkydownStatePanel(title: copy["loadError"],
                                      message: copy["loadBody"],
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
                    Button(copy[review ? "edit" : "packages"], systemImage: "chevron.backward") {
                        if review { review = false } else { selected = nil }
                    }
                    .disabled(store.sending)
                }
            }
            if selected == nil || store.receipt != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(copy["close"]) {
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
                if catalog?.stand == copy.version,
                   let group = catalog?.bereiche.first(where: { $0.pakete.contains { $0.id == initialPackageID } }),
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
        .alert(copy["switchTitle"], isPresented: Binding(
            get: { replacementPackage != nil }, set: { if !$0 { replacementPackage = nil } })) {
            Button(copy["switchAction"], role: .destructive) {
                if let replacementPackage { selectPackage(replacementPackage) }
                replacementPackage = nil
            }
            Button(copy["keep"], role: .cancel) { replacementPackage = nil }
        } message: {
            Text(copy[store.hasAttempt ? "discardPending" : "discardDraft"])
        }
        .confirmationDialog(copy["exitTitle"], isPresented: $confirmExit, titleVisibility: .visible) {
            Button(copy["exitAction"], role: .destructive) { resetSelection(); dismiss() }
            Button(copy["keep"], role: .cancel) {}
        } message: {
            Text(copy[store.hasAttempt ? "discardPending" : "discardDraft"])
        }
    }

    private var routes: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach([false, true], id: \.self) { value in
                SkydownChoiceCard(title: copy[value ? "remote" : "onsite"],
                                  subtitle: copy[value ? "remoteHint" : "onsiteHint"],
                                  isSelected: remote == value, colorScheme: colorScheme) { remote = value }
            }
        }
    }

    private func packageCard(_ package: ProductionPackageCatalog.Package, shot: Int? = nil,
                             select: (() -> Void)? = nil) -> some View {
        let label = copy["package.\(package.id).name"]
        let correction = switch package.korrekturen {
        case "–": copy["correctionsPending"]
        case "1 gebündelte Runde": copy["correctionsGrouped"]
        default: package.korrekturen
        }
        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            if let shot {
                Text(String(format: "SH %02d", shot)).font(AppTypography.sectionEyebrow).tracking(2)
                    .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
            }
            Text(label).font(AppTypography.cardTitle).accessibilityAddTraits(.isHeader)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    packagePrice(package)
                }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 3) {
                    packagePrice(package)
                }.fixedSize(horizontal: false, vertical: true)
            }
            if package.preis != nil && !package.steuer.isEmpty {
                Text(copy[package.steuer == "brutto" ? "gross" : "net"])
                    .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(copy["youGet"]).bold()
                Text(copy["package.\(package.id).delivery"])
            }
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Text(copy.format("corrections", correction))
                if select == nil {
                    Text(copy["scope"]).bold()
                    Text(copy["package.\(package.id).scope"])
                    if !package.hinweis.isEmpty {
                        Text(copy["package.\(package.id).note"]).font(.inter(.footnote))
                    }
                }
            }.foregroundStyle(AppColors.secondaryText(for: colorScheme))
            if let select {
                SkydownBrandActionButton(title: copy["request"], accent: AppColors.accent(for: colorScheme),
                                         colorScheme: colorScheme, action: select)
                    .accessibilityLabel(copy.format("requestNamed", label))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SkydownLayout.panelPadding)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
    }

    @ViewBuilder
    private func packagePrice(_ package: ProductionPackageCatalog.Package) -> some View {
        if package.ab && package.preis != nil {
            Text(copy["from"])
                .italic().font(.inter(.caption))
        }
        Text(package.preis.map { $0.formatted(.number.locale(copy.locale)) + "\u{00a0}€" } ?? copy["onRequest"])
            .font(AppTypography.figure)
    }

    private func form(_ catalog: ProductionPackageCatalog) -> some View {
        let labels = keys.map { copy["field." + $0] }
        let values = fields.mapValues { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return VStack(alignment: .leading, spacing: 12) {
            Text(copy[review ? "review" : "form"]).font(AppTypography.workspaceTitle)
                .fixedSize(horizontal: false, vertical: true)
                .id("production.review")
            if !review { Text(copy["notice"]).font(.inter(.footnote)) }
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
                                         errorMessage: value.isEmpty ? nil : ProductionPackageCatalog.Inquiry.fieldError(key, value).map { copy[$0] },
                                         axis: number ? .horizontal : .vertical,
                                         visibleLines: number ? 1...1 : 1...4)
                    }
                }
            }
            if review {
                Text(copy["notice"]).font(.inter(.footnote))
                SkydownBrandActionButton(title: copy["send"], systemImage: "paperplane.fill",
                                         accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                                         isEnabled: !store.sending, isLoading: store.sending) {
                    guard let selected else { return }
                    Task { await store.submit(package: selected.id, version: catalog.stand, fields: values) }
                }
                if store.sending {
                    SkydownStatePanel(title: copy["sending"], message: "",
                                      colorScheme: colorScheme, isLoading: true)
                }
                if let error = store.error {
                    SkydownStatePanel(title: copy["notConfirmed"], message: copy[error],
                                      colorScheme: colorScheme, tone: .error)
                }
                SkydownBrandActionButton(title: copy["edit"], accent: AppColors.accent(for: colorScheme),
                                         colorScheme: colorScheme, role: .muted, isEnabled: !store.sending) { review = false }
            } else {
                SkydownBrandActionButton(title: copy["review"], accent: AppColors.accent(for: colorScheme),
                                         colorScheme: colorScheme,
                                         isEnabled: labels.allSatisfy { !$0.isEmpty } && !keys.contains {
                                             ProductionPackageCatalog.Inquiry.fieldError($0, values[$0, default: ""]) != nil
                                         }) { review = true }
                SkydownBrandActionButton(title: copy["overview"], systemImage: "chevron.backward",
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
