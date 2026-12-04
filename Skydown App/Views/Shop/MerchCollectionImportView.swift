import SwiftUI

struct MerchCollectionImportView: View {
    @ObservedObject var store: MerchCatalogAdminStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                SwiftUI.Section {
                    Text("\(MerchCollectionSeed.pieces.count) Pieces aus dem geprüften PODpartner-Bestand als ausgeblendete Entwürfe anlegen. Kein Verkauf, keine Produktion und keine Zahlung.")
                    Text("Dieser Schritt übernimmt Kollektionen, Namen, Grundprodukt, eigene SKUs, Front-/Rückansichten und modellspezifische Größentabellen in cm. Größen/Farben werden als gesperrte Variantenentwürfe angelegt. Bestand, Lieferantenzuordnung und vollständige Preiskalkulation bleiben zu prüfen. Das ist kein automatischer PODpartner-Sync.")
                        .foregroundStyle(.secondary)
                    Text("Vorhandene Import-IDs bleiben unverändert. DELETE-Vorlagen und Dubletten sind ausgeschlossen. Die Katalogdaten werden gemeinsam gespeichert. Bilder werden vorher übertragen und bleiben bei einem Abbruch für einen erneuten Versuch erhalten.")
                        .font(.inter(.callout))
                    Text("34 komprimierte Vorschauen, zusammen unter 1 MB Bilddaten. Übertragung in deinen Firebase-Speicher; kein zusätzlicher Bilderdienst. Firebase-Gebühren richten sich nach deinem Tarif und der Nutzung.")
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    Text("TANGAJOE ist bis zur Designkorrektur ausgeschlossen. Die Farbauswahl unten ist ein Vorschlag anhand realer Modellfarben, keine bestätigte Größen-/Bestandsmatrix.")
                        .font(.inter(.callout)).foregroundStyle(.secondary)
                    Text("Zusätzlich werden \(store.legacyImportCleanupCount) alte Shopify-Testimporte archiviert und für Verkauf, Sichtbarkeit und Sync deaktiviert. Wiederherstellbar; keine Bestellungen oder Konten werden gelöscht. Bereinigung und neue Katalogdaten werden gemeinsam gespeichert.")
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
                        else { Label("Kollektion als Entwürfe übernehmen", systemImage: "square.and.arrow.down") }
                    }
                    .disabled(store.isImporting || !store.isCatalogReady || store.invalidated)
                }
            }
            .navigationTitle("Kollektionsimport")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(store.isImporting)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }.disabled(store.isImporting)
                }
            }
        }
    }
}
