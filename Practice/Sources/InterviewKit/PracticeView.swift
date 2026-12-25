import SwiftUI

// One small harness for exercising the eight models with synthetic inputs.
// In a fresh iOS 17+ SwiftUI app, import InterviewKit and show PracticeView().
@MainActor public struct PracticeView: View {
    @State private var catalog = Catalog()
    @State private var images = ImagePipeline()
    @State private var image: Image?
    @State private var previewKey = ""
    @State private var query = ""
    @State private var search = Search()
    @State private var rows: [String] = []
    @State private var expenses = ExpenseBook()
    @State private var expenseError = false
    @State private var cart = Cart()
    @State private var room = Room()
    @State private var session = Session()
    @State private var signedIn = false
    @State private var signedOut = false
    @State private var checkout = Checkout(amount: 12.50)
    @Environment(\.locale) private var locale

    public init() {}
    private var file: URL {
        URL.documentsDirectory.appending(path: "practice-expenses.json")
    }

    public var body: some View {
        Form {
            Section("1 · Pages") {
                ForEach(catalog.ids, id: \.self) { id in Text("Order \(id)") }
                Button("Load next page") {
                    guard let cursor = catalog.cursor else { return }
                    let first = cursor == "start"
                    catalog.receive(first ? [1,2] : [2,3], for: catalog.generation,
                                    at: cursor, next: first ? "two" : nil)
                }.disabled(catalog.cursor == nil)
                Button("Refresh") { catalog.reset() }
            }
            Section("2 · Cached preview") {
                // A deterministic local byte producer replaces the network.
                Picker("Symbol", selection: $previewKey) {
                    Text("None").tag("")
                    Text("Star").tag("star")
                    Text("Moon").tag("moon")
                }
                if let image { image.accessibilityLabel(Text(previewKey)) }
            }.task(id: previewKey) {
                image = nil
                let key = previewKey
                guard !key.isEmpty else { return }
                do {
                    let data = try await images.bytes(for: key) {
                        try await Task.sleep(for: .milliseconds(200))
                        return Data(key.utf8)
                    }
                    if !Task.isCancelled && previewKey == key {
                        image = Image(systemName: String(decoding: data, as: UTF8.self))
                    }
                } catch { if !Task.isCancelled && previewKey == key { image = nil } }
            }
            Section("3 · Search") {
                TextField("Fruit", text: $query)
                ForEach(rows, id: \.self) { Text($0) }
            }.task(id: query) {
                rows = []
                let operation = search.update(query) { value in
                    ["Apple", "Pear", "Peach"].filter { $0.localizedCaseInsensitiveContains(value) }
                }
                await operation?.value
                if !Task.isCancelled { rows = search.results }
            }
            Section("4 · Offline expenses") {
                Text("Pending: \(expenses.entries.values.filter(\.pending).count)")
                Button("Record 125 cents") {
                    do { try expenses.commit(UUID(), cents: 125, to: file) }
                    catch { expenseError = true }
                }.disabled(expenseError)
                Button("Acknowledge one") {
                    guard let id = expenses.entries.first(where: { $0.value.pending })?.key else { return }
                    do { try expenses.acknowledge(id, to: file) }
                    catch { expenseError = true }
                }.disabled(expenseError)
                if expenseError { Text("Cannot access the demo file. Existing records were preserved.") }
            }.onAppear {
                if FileManager.default.fileExists(atPath: file.path) {
                    do { expenses = try ExpenseBook.open(file) }
                    catch { expenseError = true }
                }
            }
            Section("5 · Cart") {
                Stepper("Tea: \(cart.quantities["tea", default: 0])", value: Binding(
                    get: { cart.quantities["tea", default: 0] },
                    set: { cart.set("tea", quantity: $0) }
                ), in: 0...10)
                if let cents = cart.total(price: { _ in 125 }) { Text("Total: \(cents) cents") }
            }
            Section("6 · Chat") {
                Button("Receive second") { room.merge(.init("b", 2, 0, "Second")) }
                Button("Receive first") { room.merge(.init("a", 1, 0, "First")) }
                Text("Contiguous through \(room.caughtUpThrough)")
                ForEach(room.timeline, id: \.id) { Text($0.text) }
            }
            Section("7 · Simulated session") {
                Text(signedOut ? "Signed out" : signedIn ? "Ready" : "Waiting")
                Button("Request access") {
                    Task {
                        let result = try? await session.access {
                            try await Task.sleep(for: .seconds(1))
                            return "demo"
                        }
                        if !signedOut { signedIn = result != nil }
                    }
                }.disabled(signedOut)
                Button("Sign out") {
                    signedOut = true
                    signedIn = false
                    Task { await session.logout() }
                }
            }
            Section("8 · Accessible checkout") {
                Text(checkout.formatted(locale: locale))
                    .accessibilityLabel("Total")
                    .accessibilityValue(Text(checkout.formatted(locale: locale)))
                Button("Confirm demo order") {
                    guard checkout.begin() else { return }
                    Task {
                        try? await Task.sleep(for: .seconds(1))
                        checkout.finish(accepted: true)
                    }
                }.disabled(checkout.state == .submitting || checkout.state == .accepted)
                if checkout.state == .submitting { Text("Submitting") }
                if checkout.state == .accepted { Text("Order accepted") }
            }
        }
    }
}
