import FirebaseAuth
import SwiftUI

struct ProductionPackageView: View {
    @State private var catalog = ProductionPackageCatalog.load()
    @State private var remote: Bool?
    @State private var selected: ProductionPackageCatalog.Package?
    @State private var fields: [String: String] = [:]
    @State private var review = false
    @State private var listener: AuthStateDidChangeListenerHandle?
    @State private var accountUID: String?
    @StateObject private var store = ProductionPackageInquiryStore()

    private let navy = Color(red: 7/255, green: 19/255, blue: 31/255)
    private let steel = Color(red: 16/255, green: 35/255, blue: 50/255)
    private let ice = Color(red: 232/255, green: 242/255, blue: 252/255)
    private let accent = Color(red: 140/255, green: 181/255, blue: 212/255)
    private var keys: [String] {
        ["project", "deliverables", "date"] + (remote == true
            ? ["rawMinutes", "cameraCount"] : ["location", "participants"])
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Filmproduktion").font(.system(.largeTitle, design: .serif).bold())
                if let catalog {
                    if let receipt = store.receipt {
                        Text("Anfrage gesendet").font(.title2.bold())
                        Text("SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.")
                        Text(receipt.requestID).font(.caption).textSelection(.enabled)
                        Button("Zur Paketübersicht") { resetSelection() }
                    } else if let selected {
                        packageCard(selected)
                        form(catalog)
                    } else {
                        routes
                        Text(catalog.hinweis).font(.footnote)
                        if let remote {
                            ForEach(catalog.bereiche.filter { $0.bereich == (remote ? "Auf Distanz" : "Vor Ort") },
                                    id: \.gruppe) { group in
                                Text(group.gruppe).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                                ForEach(group.pakete) { package in
                                    VStack(alignment: .leading, spacing: 10) {
                                        packageCard(package)
                                        Button("Paket auswählen") {
                                            selected = package
                                            store.reset(account: accountUID)
                                        }.buttonStyle(.bordered)
                                    }
                                }
                            }
                            DisclosureGroup("Was im Paket nicht enthalten ist") {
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
                    Text("Paketkatalog konnte nicht geladen werden.")
                }
                Image("SkydownBrandLogo").resizable().scaledToFit()
                    .frame(width: 92, height: 35).accessibilityLabel("SKYDOWN")
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }.padding(20).frame(maxWidth: 700)
        }
        .background(navy.ignoresSafeArea()).foregroundStyle(ice).tint(accent)
        .environment(\.colorScheme, .dark)
        .navigationTitle("SKYDOWN")
        .onAppear {
            guard listener == nil else { return }
            listener = Auth.auth().addStateDidChangeListener { _, user in
                let uid = user?.uid
                Task { @MainActor in
                    guard accountUID != uid else { return }
                    accountUID = uid
                    resetSelection()
                }
            }
        }
        .onDisappear {
            if let listener { Auth.auth().removeStateDidChangeListener(listener) }
            listener = nil
            resetSelection()
        }
    }

    private var routes: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach([false, true], id: \.self) { value in
                Button {
                    remote = value
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(value ? "Schnitt & Grading auf Distanz" : "Dreh vor Ort").bold()
                        Text(value ? "Ich habe schon Material." : "Ich brauche jemanden, der filmt.")
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.buttonStyle(.bordered)
                    .accessibilityAddTraits(remote == value ? .isSelected : [])
            }
        }
    }

    private func packageCard(_ package: ProductionPackageCatalog.Package) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(package.name).font(.system(.title2, design: .serif)).accessibilityAddTraits(.isHeader)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                if package.ab { Text("ab").italic().font(.caption) }
                Text(package.amount).font(.system(.title3, design: .serif).weight(.semibold))
            }
            if !package.steuer.isEmpty { Text(package.steuer).font(.caption).foregroundStyle(accent) }
            Text("Du bekommst").bold()
            Text(package.lieferung)
            Text("Umfang").bold()
            Text(package.umfang)
            Text("Korrekturen: \(package.korrekturen == "–" ? "wird im konkreten Angebot festgelegt" : package.korrekturen)")
            if !package.hinweis.isEmpty { Text(package.hinweis).font(.footnote) }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(steel, in: RoundedRectangle(cornerRadius: 16))
    }

    private func form(_ catalog: ProductionPackageCatalog) -> some View {
        let labels = catalog.anfrage.immer + (remote == true ? catalog.anfrage.aufDistanz : catalog.anfrage.vorOrt)
        let values = fields.mapValues { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return VStack(alignment: .leading, spacing: 12) {
            Text(review ? "Angaben prüfen" : "Unverbindliche Anfrage").font(.title2.bold())
            ForEach(Array(zip(keys, labels)), id: \.0) { key, label in
                VStack(alignment: .leading, spacing: 5) {
                    Text(label).bold()
                    if review {
                        Text(values[key] ?? "")
                    } else {
                        TextField(label, text: Binding(get: { fields[key] ?? "" }, set: { fields[key] = $0 }),
                                  axis: .vertical)
                            .keyboardType(["rawMinutes", "cameraCount"].contains(key) ? .numberPad : .default)
                            .textFieldStyle(.roundedBorder)
                    }
                }
            }
            if review {
                Text(catalog.hinweis).font(.footnote)
                Button("Unverbindlich anfragen") {
                    guard let selected else { return }
                    Task { await store.submit(package: selected.id, version: catalog.stand, fields: values) }
                }.buttonStyle(.borderedProminent).disabled(store.sending)
                if store.sending { ProgressView("Anfrage wird gesendet") }
                if let error = store.error { Text(error) }
                Button("Angaben ändern") { review = false }.disabled(store.sending)
            } else {
                Button("Angaben prüfen") { review = true }.buttonStyle(.borderedProminent)
                    .disabled(keys.count != labels.count || keys.contains { values[$0, default: ""].isEmpty })
                Button("Zur Paketübersicht") { resetSelection() }
            }
        }
    }

    private func resetSelection() {
        selected = nil
        fields = [:]
        review = false
        store.reset(account: accountUID)
    }
}
