import Foundation
import SwiftData
import Testing
import Observation

private struct Receipt: Sendable {
    let cents: Int
}

@concurrent private func double(_ receipt: Receipt) async -> Int {
    // The fixture bounds cents so doubling fits in Int.
    receipt.cents * 2
}

@Test @MainActor func immutableSnapshot() async {
    var cents = 50
    let receipt = Receipt(cents: cents)
    let read: @Sendable () -> Int = { [cents] in cents }
    cents = 75
    async let amount = double(receipt)
    async let fee = double(Receipt(cents: 5))
    let sum = await amount + fee
    #expect(sum == 110)
    #expect(read() == 50)
    #expect(cents == 75)
}

private final class Draft {
    var title = "Lunch"
}

private actor Archive {
    nonisolated let name = "Saved"
    private var draft: Draft?
    func accept(_ value: sending Draft) { draft = value }
    func title() -> String? { draft?.title }
}

@Test func transferOnce() async {
    let archive = Archive()
    let draft = Draft()
    await archive.accept(draft)
    // Reading draft.title again here would reuse transferred mutable state.
    #expect(archive.name == "Saved")
    #expect(await archive.title() == "Lunch")
}

@Model final class SavedNote {
    var title: String
    init(title: String) { self.title = title }
}

@Test @MainActor func freshContext() throws {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let store = try ModelContainer(for: SavedNote.self, configurations: config)
    let writer = ModelContext(store)
    writer.insert(SavedNote(title: "Pick up"))
    try writer.save()
    let reader = ModelContext(store)
    let result = try reader.fetch(FetchDescriptor<SavedNote>())
    let note = try #require(result.first)
    #expect(note.title == "Pick up")
}

@Observable private final class Total {
    var units = 1
}

@propertyWrapper private struct Stars {
    private var count: Int
    init(wrappedValue: Int) { count = min(5, max(0, wrappedValue)) }
    var wrappedValue: Int {
        get { count }
        set { count = min(5, max(0, newValue)) }
    }
    var projectedValue: Bool { count == 5 }
}

private protocol Display { var title: String { get } }
private struct Rating: Display {
    @Stars var value = 0
    var title: String { $value ? "Full" : String(value) }
}
extension SavedNote: Display {}

private func initial() -> some Display { Rating() }

@Test @MainActor func hiddenAndErasedTypes() {
    let model = Total()
    model.units = 8
    var rating = Rating()
    rating.value = model.units
    #expect(rating.value == 5)
    let mixed: [any Display] = [initial(), rating, SavedNote(title: "Other")]
    #expect(mixed.map(\.title) == ["0", "Full", "Other"])
}
