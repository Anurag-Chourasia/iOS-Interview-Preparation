import Foundation

// 1. One active query generation. A cursor may advance only once.
public struct Catalog {
    public private(set) var ids: [Int] = []
    public private(set) var cursor: String? = "start"
    public private(set) var generation = UUID()
    private var consumed: Set<String> = []
    private var seen: Set<Int> = []
    public init() {}
    public mutating func reset() { self = Catalog() }
    public mutating func receive(_ page: [Int], for token: UUID, at request: String, next: String?) {
        guard token == generation, request == cursor, consumed.insert(request).inserted else { return }
        for id in page where seen.insert(id).inserted { ids.append(id) }
        cursor = next.flatMap { consumed.contains($0) ? nil : $0 }
    }
}

// 2. Share in-flight bytes. Keys must include account, asset revision and rendition.
// The pipeline deliberately lets a shared download finish when one consumer leaves.
public actor ImagePipeline {
    private let cache = NSCache<NSString, NSData>()
    private var active: [String: Task<Data, Error>] = [:]
    private let admissionLimit: Int
    public init(budget: Int = 4_000_000) {
        admissionLimit = max(0, budget)
        cache.totalCostLimit = admissionLimit
    }
    public func bytes(for key: String, load: @escaping @Sendable () async throws -> Data) async throws -> Data {
        let cacheKey = key as NSString
        if let cached = cache.object(forKey: cacheKey) { return cached as Data }
        if let pending = active[key] { return try await pending.value }
        let job = Task { try await load() }
        active[key] = job
        defer { active[key] = nil }
        let data = try await job.value
        // NSCache treats its limit as a hint. Skip individually oversized entries.
        if !data.isEmpty && data.count <= admissionLimit {
            cache.setObject(data as NSData, forKey: cacheKey, cost: data.count)
        }
        return data
    }
}

// 3. Generate a new identity even when the text returns to its previous value.
@MainActor public final class Search {
    public private(set) var results: [String] = []
    public private(set) var failed = false
    private var ticket = UUID()
    private var current: Task<Void, Never>?
    public init() {}
    @discardableResult
    public func update(_ text: String, delay: Duration = .milliseconds(250),
                       fetch: @escaping @Sendable (String) async throws -> [String]) -> Task<Void, Never>? {
        current?.cancel()
        ticket = UUID()
        let request = ticket
        failed = false
        results = []
        guard !text.isEmpty else { current = nil; return nil }
        let job = Task { [weak self] in
            do {
                try await Task.sleep(for: delay)
                let rows = try await fetch(text)
                guard self?.ticket == request, !Task.isCancelled else { return }
                self?.results = rows
            } catch {
                guard self?.ticket == request, !Task.isCancelled else { return }
                self?.failed = true
            }
        }
        current = job
        return job
    }
}

// 4. One writer, one currency. Persist intent and acknowledgment state in a single file.
public struct ExpenseBook: Codable {
    public struct Entry: Codable {
        public let cents: Int
        public var pending: Bool
    }
    public private(set) var entries: [UUID: Entry] = [:]
    public init() {}
    public mutating func commit(_ id: UUID, cents: Int, to file: URL) throws {
        guard cents > 0, entries[id] == nil else { return }
        var copy = self
        copy.entries[id] = Entry(cents: cents, pending: true)
        try copy.save(file)
        self = copy
    }
    public mutating func acknowledge(_ id: UUID, to file: URL) throws {
        guard entries[id]?.pending == true else { return }
        var copy = self
        copy.entries[id]?.pending = false
        try copy.save(file)
        self = copy
    }
    private func save(_ url: URL) throws {
        try JSONEncoder().encode(self).write(to: url, options: .atomic)
    }
    public static func open(_ url: URL) throws -> Self {
        try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
    }
}

// 5. Authoritative price lookup is injected. A missing price invalidates the quote.
public struct Cart {
    public private(set) var quantities: [String: Int] = [:]
    public init() {}
    public mutating func set(_ id: String, quantity: Int) {
        quantities[id] = quantity > 0 ? quantity : nil
    }
    public func total(price: (String) -> Int?) -> Int? {
        var sum = 0
        for (id, count) in quantities {
            guard let unit = price(id), unit >= 0 else { return nil }
            let product = count.multipliedReportingOverflow(by: unit)
            let addition = sum.addingReportingOverflow(product.partialValue)
            guard !product.overflow, !addition.overflow else { return nil }
            sum = addition.partialValue
        }
        return sum
    }
}

// 6. Sequence numbers are positive, unique per room and dense from one.
// Higher revisions may edit text but cannot move a message.
public struct Room {
    public struct Message: Equatable {
        public let id: String
        public let sequence: Int
        public let revision: Int
        public let text: String
        public init(_ id: String, _ sequence: Int, _ revision: Int, _ text: String) {
            self.id = id
            self.sequence = sequence
            self.revision = revision
            self.text = text
        }
    }
    private var items: [String: Message] = [:]
    private var owner: [Int: String] = [:]
    public init() {}
    public var timeline: [Message] { items.values.sorted { $0.sequence < $1.sequence } }
    public var caughtUpThrough: Int {
        var last = 0
        for message in timeline {
            guard message.sequence == last + 1 else { break }
            last = message.sequence
        }
        return last
    }
    @discardableResult public mutating func merge(_ message: Message) -> Bool {
        guard message.sequence > 0, message.revision >= 0 else { return false }
        if let id = owner[message.sequence], id != message.id { return false }
        if let old = items[message.id] {
            guard old.sequence == message.sequence, old.revision < message.revision else { return false }
        }
        items[message.id] = message
        owner[message.sequence] = message.id
        return true
    }
}

// 7. Simulated credentials only. Logout invalidates every suspended waiter.
public actor Session {
    public enum Failure: Error { case signedOut }
    private var generation = UUID()
    private var signedIn = true
    private var token: String?
    private var refresh: Task<String, Error>?
    public init() {}
    public func logout() {
        generation = UUID()
        signedIn = false
        token = nil
        refresh?.cancel()
        refresh = nil
    }
    public func access(renew: @escaping @Sendable () async throws -> String) async throws -> String {
        guard signedIn else { throw Failure.signedOut }
        if let token { return token }
        let start = generation
        let job: Task<String, Error>
        let created = refresh == nil
        if let pending = refresh { job = pending }
        else {
            job = Task { try await renew() }
            refresh = job
        }
        defer { if created && start == generation { refresh = nil } }
        let result = try await job.value
        guard signedIn, start == generation else { throw Failure.signedOut }
        token = result
        return result
    }
}

// 8. Keep the visible and spoken amount derived from one decimal quantity.
public struct Checkout {
    public enum State { case ready, submitting, failed, accepted }
    public private(set) var state: State = .ready
    public let amount: Decimal
    public init(amount: Decimal) { self.amount = amount }
    public func formatted(locale: Locale) -> String {
        amount.formatted(.currency(code: "GBP").locale(locale))
    }
    public mutating func begin() -> Bool {
        guard amount > 0, state == .ready || state == .failed else { return false }
        state = .submitting
        return true
    }
    public mutating func finish(accepted: Bool) {
        guard state == .submitting else { return }
        state = accepted ? .accepted : .failed
    }
}
