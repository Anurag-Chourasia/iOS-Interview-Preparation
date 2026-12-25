import Foundation
import Testing
import InterviewKit

@Test func overlappingPages() {
    var page = Catalog()
    let token = page.generation
    page.receive([1, 2], for: token, at: "start", next: "b")
    page.receive([2, 3], for: token, at: "b", next: "start")
    #expect(page.ids == [1, 2, 3])
    #expect(page.cursor == nil)
    page.reset()
    page.receive([1], for: token, at: "start", next: nil)
    #expect(page.ids.isEmpty)
}

private actor Counter {
    var calls = 0
    func count() -> Int { calls += 1; return calls }
}

@Test func sharedImage() async throws {
    let calls = Counter()
    let images = ImagePipeline()
    let load: @Sendable () async -> Data = { Data([UInt8(await calls.count())]) }
    async let a = images.bytes(for: "photo", load: load)
    async let b = images.bytes(for: "photo", load: load)
    let pair = try await (a,b)
    #expect(pair.0 == pair.1)
    #expect(await calls.calls == 1)
}

private actor Gate {
    private var parked: CheckedContinuation<Void, Never>?
    private var listener: CheckedContinuation<Void, Never>?
    func park() async {
        await withCheckedContinuation { c in
            parked = c
            listener?.resume()
            listener = nil
        }
    }
    func waitForArrival() async {
        if parked == nil { await withCheckedContinuation { listener = $0 } }
    }
    func release() { parked?.resume(); parked = nil }
}

@Test @MainActor func staleSearch() async {
    let gate = Gate()
    let search = Search()
    let old = search.update("a", delay: .zero) { _ in await gate.park(); return ["old"] }
    await gate.waitForArrival()
    search.update("b") { _ in ["b"] }
    let latest = search.update("a", delay: .zero) { _ in ["new"] }
    await latest?.value
    await gate.release()
    await old?.value
    #expect(search.results == ["new"])
    search.update("") { _ in ["unexpected"] }
    #expect(search.results.isEmpty)
}

@Test func durableOutbox() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var book = ExpenseBook()
    let id = UUID()
    try book.commit(id, cents: 399, to: file)
    book = try ExpenseBook.open(file)
    #expect(book.entries[id]?.pending == true)
    try book.acknowledge(id, to: file)
    try book.commit(id, cents: 399, to: file)
    #expect(try ExpenseBook.open(file).entries[id]?.pending == false)
}

@Test(arguments: [0, 1, 3])
func quote(quantity: Int) {
    var cart = Cart()
    cart.set("tea", quantity: quantity)
    #expect(cart.total { _ in 125 } == 125 * quantity)
    if quantity > 0 { #expect(cart.total { _ in nil } == nil) }
    cart.set("tea", quantity: 2)
    #expect(cart.total { _ in Int.max } == nil)
}

@Test func messageGaps() {
    var room = Room()
    room.merge(.init("b", 2, 2, "edited"))
    #expect(room.caughtUpThrough == 0)
    room.merge(.init("a", 1, 0, "first"))
    room.merge(.init("b", 2, 1, "stale"))
    #expect(room.caughtUpThrough == 2)
    #expect(room.timeline.map(\.text) == ["first", "edited"])
}

@Test func logoutDuringRefresh() async throws {
    let gate = Gate()
    let session = Session()
    let attempt = Task { try await session.access { await gate.park(); return "late" } }
    await gate.waitForArrival()
    await session.logout()
    await gate.release()
    await #expect(throws: Session.Failure.signedOut) { try await attempt.value }
}

@Test func accessibleCheckout() {
    var checkout = Checkout(amount: 12.50)
    #expect(checkout.formatted(locale: Locale(identifier: "en_GB")).contains("12.50"))
    let first = checkout.begin()
    let repeatTap = checkout.begin()
    #expect(first && !repeatTap)
    checkout.finish(accepted: true)
    #expect(checkout.state == .accepted)
}

// A deterministic reentrancy counterexample. Both callers pass the same stale check.
private actor Desk {
    var stock = 1
    func broken(pause: @Sendable () async -> Void) async -> Bool {
        guard stock > 0 else { return false }
        await pause()
        stock -= 1
        return true
    }
    func reserve() -> Bool {
        guard stock > 0 else { return false }
        stock -= 1
        return true
    }
}

@Test func oneSeatTwoBuyers() async {
    let a = Gate(), b = Gate(), bad = Desk()
    async let first = bad.broken { await a.park() }
    async let second = bad.broken { await b.park() }
    await a.waitForArrival()
    await b.waitForArrival()
    await a.release()
    await b.release()
    let receipts = await (first, second)
    #expect(receipts.0 && receipts.1)
    #expect(await bad.stock == -1)
    let good = Desk()
    async let left = good.reserve()
    async let right = good.reserve()
    let accepted = await [left, right]
    #expect(accepted.filter { $0 }.count == 1)
    #expect(await good.stock == 0)
}

@Test func sharedSession() async throws {
    let calls = Counter()
    let session = Session()
    let renew: @Sendable () async -> String = { String(await calls.count()) }
    async let a = session.access(renew: renew)
    async let b = session.access(renew: renew)
    let result = try await [a, b]
    #expect(result == ["1", "1"])
    #expect(await calls.calls == 1)
}

@Test func failedImageCanRetry() async throws {
    enum Offline: Error { case unavailable }
    let images = ImagePipeline()
    await #expect(throws: Offline.unavailable) {
        try await images.bytes(for: "icon") { throw Offline.unavailable }
    }
    let data = try await images.bytes(for: "icon") { Data([42]) }
    #expect(data == Data([42]))
}

@Test func oversizedDataBypassesCache() async throws {
    let images = ImagePipeline(budget: 1)
    let first = try await images.bytes(for: "large") { Data([1,2]) }
    let second = try await images.bytes(for: "large") { Data([3,4]) }
    #expect(first == Data([1,2]))
    #expect(second == Data([3,4]))
}
