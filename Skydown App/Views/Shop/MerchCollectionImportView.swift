import SwiftUI

struct MerchCollectionImportView: View {
    @ObservedObject var store: MerchCatalogAdminStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                SwiftUI.Section {
                    Text(AppLocalized.format("shop.merch_collection_import.create_pieces_from_the", fallback: "%@ Pieces aus dem geprüften PODpartner-Bestand als ausgeblendete Entwürfe anlegen. Kein Verkauf, keine Produktion und keine Zahlung.", "\(MerchCollectionSeed.pieces.count)"))
                    Text(AppLocalized.text("shop.merch_collection_import.this_step_imports_collections", fallback: "Dieser Schritt übernimmt Kollektionen, Namen, Grundprodukt, eigene SKUs, Front-/Rückansichten und modellspezifische Größentabellen in cm. Größen/Farben werden als gesperrte Variantenentwürfe angelegt. Bestand, Lieferantenzuordnung und vollständige Preiskalkulation bleiben zu prüfen. Das ist kein automatischer PODpartner-Sync."))
                        .foregroundStyle(.secondary)
                    Text(AppLocalized.text("shop.merch_collection_import.existing_import_ids_stay", fallback: "Vorhandene Import-IDs bleiben unverändert. DELETE-Vorlagen und Dubletten sind ausgeschlossen. Die Katalogdaten werden gemeinsam gespeichert. Bilder werden vorher übertragen und bleiben bei einem Abbruch für einen erneuten Versuch erhalten."))
                        .font(.inter(.callout))
                    Text(AppLocalized.text("shop.merch_collection_import.34_compressed_previews_together", fallback: "34 komprimierte Vorschauen, zusammen unter 1 MB Bilddaten. Übertragung in deinen Firebase-Speicher; kein zusätzlicher Bilderdienst. Firebase-Gebühren richten sich nach deinem Tarif und der Nutzung."))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    Text(AppLocalized.text("shop.merch_collection_import.tangajoe_is_excluded_until", fallback: "TANGAJOE ist bis zur Designkorrektur ausgeschlossen. Die Farbauswahl unten ist ein Vorschlag anhand realer Modellfarben, keine bestätigte Größen-/Bestandsmatrix."))
                        .font(.inter(.callout)).foregroundStyle(.secondary)
                    Text(AppLocalized.format("shop.merch_collection_import.in_addition_old_shopify", fallback: "Zusätzlich werden %@ alte Shopify-Testimporte archiviert und für Verkauf, Sichtbarkeit und Sync deaktiviert. Wiederherstellbar; keine Bestellungen oder Konten werden gelöscht. Bereinigung und neue Katalogdaten werden gemeinsam gespeichert.", "\(store.legacyImportCleanupCount)"))
                        .font(.inter(.callout))
                }
                ForEach(MerchCollectionSeed.collections) { collection in
                    SwiftUI.Section(collection.title) {
                        Text(collection.colorwayBrief).font(.inter(.callout).weight(.medium))
                        ForEach(MerchCollectionSeed.pieces.filter { $0.collectionID == collection.id }) { piece in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(piece.title)
                                Text(piece.description).font(.inter(.caption)).foregroundStyle(.secondary)
                                if !piece.colorwayPlan.proposedColors.isEmpty {
                                    Text(piece.colorwayPlan.proposedColors.joined(separator: " · "))
                                        .font(.inter(.callout))
                                }
                                if let note = piece.colorwayPlan.note {
                                    Text(note).font(.inter(.caption)).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                if let notice = store.importNotice {
                    SwiftUI.Section { Label(notice, systemImage: "checkmark.circle") }
                }
                if let error = store.errorMessage {
                    SwiftUI.Section { Text(error).foregroundStyle(.red).textSelection(.enabled) }
                }
                SwiftUI.Section {
                    Button {
                        Task { await store.importReviewedCollectionDrafts() }
                    } label: {
                        if store.isImporting { ProgressView("Bilder und Entwürfe werden übernommen …") }
                        else { Label(AppLocalized.text("shop.merch_collection_import.import_collection_as_drafts", fallback: "Kollektion als Entwürfe übernehmen"), systemImage: "square.and.arrow.down") }
                    }
                    .disabled(store.isImporting || !store.isCatalogReady || store.invalidated)
                }
            }
            .navigationTitle(AppLocalized.text("shop.merch_collection_import.collection_import", fallback: "Kollektionsimport"))
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(store.isImporting)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Schließen")) { dismiss() }.disabled(store.isImporting)
                }
            }
        }
    }
}
