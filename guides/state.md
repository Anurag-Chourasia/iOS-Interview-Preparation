# Choosing what to remember

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Browse the coding problems](coding.md)

In a coding round, ask which part of yesterday's work you need to answer today's question. Run these Swift examples independently. Unless the example checks overflow, assume arithmetic fits in Int and inputs fit in memory.

## Count ways up a staircase

**You may climb one or two steps at a time. How many routes reach step n?** Every arrival comes from one of two previous steps. Those groups cannot overlap because their last jumps differ.

```swift
func routes(_ n: Int) -> Int? {
    guard n >= 0 else { return nil }
    var earlier = 1
    var current = 1
    for _ in 1..<max(1, n) {
        let (next, overflow) = current.addingReportingOverflow(earlier)
        guard !overflow else { return nil }
        (earlier, current) = (current, next)
    }
    return current
}
assert(routes(0) == 1)
assert(routes(4) == 5)
assert(routes(1000) == nil)
```

**How can zero steps have a route?** Staying put is the one empty sequence. Counting it lets the first two-step jump start from the floor. Counts grow quickly, so the function returns nil on overflow. O(n) time and O(1) space.

## Choose nonadjacent appointments

**Maximize fees when consecutive appointments conflict.** Either skip today's appointment and keep yesterday's best total, or take it and add the best total from two days ago. The same recurrence solves the house robber exercise.

```swift
func fees(_ offers: [Int]) -> Int {
    var older = 0
    var best = 0
    for offer in offers {
        (older, best) = (best, max(best, older + offer))
    }
    return best
}
assert(fees([6, 10, 6]) == 12)
assert(fees([-4, -2]) == 0)
```

**Why skip the biggest appointment?** Taking 10 blocks both sixes. Empty selection is allowed here. If the first and last appointments also conflict, compare two runs excluding one endpoint each and handle a single appointment separately. O(n) time and O(1) space.

## Pay with the fewest coins

**Can you always take the largest coin first?** With unlimited coins worth 1, 3 and 4, paying 6 greedily takes three coins. Two threes win. Let each amount remember the cheapest way to reach it.

```swift
func minimumCoins(_ coins: [Int], total: Int) -> Int? {
    guard total >= 0, total < Int.max, coins.allSatisfy({ $0 > 0 }) else { return nil }
    var cost = Array(repeating: Int.max, count: total + 1)
    cost[0] = 0
    for amount in cost.indices.dropFirst() {
        for coin in coins where coin <= amount {
            let prior = cost[amount - coin]
            if prior != Int.max { cost[amount] = min(cost[amount], prior + 1) }
        }
    }
    return cost[total] == Int.max ? nil : cost[total]
}
assert(minimumCoins([1, 3, 4], total: 6) == 2)
assert(minimumCoins([2], total: 3) == nil)
assert(minimumCoins([], total: 0) == 0)
assert(minimumCoins([0, 1], total: 2) == nil)
```

**What if each coin can be used once?** This table can reuse the same coin indefinitely. For one-use coins, process coins on the outside and amounts downward on the inside. O(total × coin count) time for positive totals and nonempty input, O(total) space. Cap externally supplied amounts before allocation.

## Largest value in the last k readings

**How can we discard a reading before it expires?** A newer reading at least as large will outlive the old one. Keep candidate indices in decreasing value order. The front supplies the answer. A circular buffer avoids shifting the queue.

```swift
func peaks(_ a: [Int], width: Int) -> [Int] {
    guard width > 0, width <= a.count else { return [] }
    var slots = Array(repeating: 0, count: width)
    var head = 0
    var size = 0
    var result: [Int] = []
    for i in a.indices {
        if size > 0 && slots[head] <= i - width {
            head = (head + 1) % width
            size -= 1
        }
        while size > 0 && a[slots[(head + size - 1) % width]] <= a[i] {
            size -= 1
        }
        slots[(head + size) % width] = i
        size += 1
        if i >= width - 1 { result.append(a[slots[head]]) }
    }
    return result
}
assert(peaks([5, 5, 1, 4, 2], width: 2) == [5, 5, 4, 4])
assert(peaks([3, 1], width: 1) == [3, 1])
assert(peaks([], width: 0).isEmpty)
```

**Why indices instead of values?** Equal readings have different expiry times. Each index enters once and leaves at most once, so O(n) time and O(k) working space despite the inner loop.

## Moving average of a live feed

**Do we also discard smaller readings for an average?** Every reading affects the sum. Keep the last k values in arrival order. As a new sample arrives, subtract the one it replaces.

```swift
struct Meter {
    private var values: [Double]
    private var cursor = 0
    private var count = 0
    private var sum = 0.0
    init?(width: Int) {
        guard width > 0 else { return nil }
        values = Array(repeating: 0, count: width)
    }
    mutating func record(_ value: Double) -> Double {
        sum -= values[cursor]
        values[cursor] = value
        sum += value
        cursor = (cursor + 1) % values.count
        count = min(count + 1, values.count)
        return sum / Double(count)
    }
}
var meter = Meter(width: 2)!
let readings = [2.0, 8.0, 4.0].map { meter.record($0) }
assert(readings == [2, 5, 6])
assert(Meter(width: 0) == nil)
```

**Why divide the first sample by one?** Empty slots are missing data. The first sample is the entire observed window. Require finite values and bounded sums. Long runs can accumulate rounding error, so consider periodically rebuilding the sum. O(k) initialization and space, O(1) per update with unique storage.

## Most frequent error codes

**Which k codes occur most often?** Count first. Sort unique codes by frequency descending, then numeric value ascending to make ties reproducible.

```swift
func frequent(_ codes: [Int], k: Int) -> [Int]? {
    var hits: [Int: Int] = [:]
    for code in codes { hits[code, default: 0] += 1 }
    guard k >= 0, k <= hits.count else { return nil }
    let ranked = hits.sorted { a, b in
        a.value == b.value ? a.key < b.key : a.value > b.value
    }
    return ranked.prefix(k).map { $0.key }
}
assert(frequent([503, 404, 503, 401], k: 2) == [503, 401])
assert(frequent([404], k: 2) == nil)
```

**What if k is tiny?** A heap of at most k entries can evict the worst retained candidate after each insertion. Put lower counts and, on ties, larger codes at the root. Sort the finalists for display. Full sorting takes expected O(n + u log u) time and O(u) space for u unique codes. The heap reduces ranking work to O(u log(k + 1)) for positive k. Exact counts still need storage.

## Arrange every stop

**List every distinct route through the supplied stops.** Choose a remaining stop, recurse, then restore the choice. Equal stop labels are interchangeable here. A local set prevents repeating the same choice at one depth.

```swift
func arrangements(_ stops: [Int]) -> [[Int]] {
    var a = stops
    var output: [[Int]] = []
    func visit(_ depth: Int) {
        if depth == a.count {
            output.append(a)
            return
        }
        var chosen = Set<Int>()
        for i in depth..<a.count where chosen.insert(a[i]).inserted {
            a.swapAt(depth, i)
            visit(depth + 1)
            a.swapAt(depth, i)
        }
    }
    visit(0)
    return output
}
assert(arrangements([1, 1, 2]).count == 3)
assert(arrangements([]) == [[]])
```

**Why a set per depth?** A global set would prevent using the second 1 later in the route. For distinct inputs there are n! routes and O(n × n!) time including output copies. The stack has depth n. The live per-level sets can use O(n²) auxiliary space.

## Pick any subset

**Which optional toppings can we choose?** Sort first. Emit the current selection, then try each possible next topping. Skip an equal sibling at the same depth while allowing additional copies deeper down.

```swift
func selections(_ input: [Int]) -> [[Int]] {
    let a = input.sorted()
    var picked: [Int] = []
    var result: [[Int]] = []
    func extend(_ start: Int) {
        result.append(picked)
        for i in start..<a.count {
            if i > start && a[i] == a[i - 1] { continue }
            picked.append(a[i])
            extend(i + 1)
            picked.removeLast()
        }
    }
    extend(0)
    return result
}
assert(selections([2, 2]) == [[], [2], [2, 2]])
assert(selections([1, 2, 3]).count == 8)
```

**Why is the empty selection present?** Choosing nothing is valid. Every distinct item doubles the number of possibilities. Worst-case O(n × 2ⁿ) time including output and O(n) auxiliary space beyond returned selections.

## Longest increasing subsequence

**How many readings can you retain in strictly increasing order while skipping noise?** For each possible length keep the smallest final reading seen so far. A smaller tail leaves at least as much room for extension. Replace the first tail greater than or equal to the current reading.

```swift
func rising(_ values: [Int]) -> Int {
    var tails: [Int] = []
    for value in values {
        var left = 0
        var right = tails.count
        while left < right {
            let mid = left + (right - left) / 2
            if tails[mid] < value { left = mid + 1 }
            else { right = mid }
        }
        if left == tails.count { tails.append(value) }
        else { tails[left] = value }
    }
    return tails.count
}
assert(rising([2, 4, 7, 1]) == 3)
assert(rising([5, 5, 5]) == 1)
```

**Can I return tails as the sequence?** The first example ends with tails [1, 4, 7], but 1 arrived last. Preserve predecessor indices to reconstruct an actual path. O(n log n) time and O(n) space.

## Edit distance between labels

**How many single-character insertions, deletions and substitutions convert one label into another?** Each cell compares two prefixes. The previous row represents a shorter source. The cell to the left represents a shorter target. The diagonal consumes one character from each.

```swift
func edits(_ source: String, _ target: String) -> Int {
    let b = Array(target)
    var previous = Array(0...b.count)
    for (i, c) in source.enumerated() {
        var row = [i + 1]
        for j in b.indices {
            let replace = previous[j] + (c == b[j] ? 0 : 1)
            row.append(min(previous[j + 1] + 1, row[j] + 1, replace))
        }
        previous = row
    }
    return previous[b.count]
}
assert(edits("tea", "team") == 1)
assert(edits("ab", "ba") == 2)
assert(edits("", "🙂") == 1)
```

**Why does swapping two letters cost two?** Transposition is outside this operation set. Adding it changes the recurrence. With bounded character costs, O((m + 1)(n + 1)) time and O(n + 1) space for target length n. Two rows give the distance but lose the full edit history.

## One signal among triples

**Every integer occurs three times except one that occurs once. Can we recover it without a dictionary?** Count set bits independently modulo three. Each repeated value contributes either zero or three ones to each column.

```swift
func unmatched(_ readings: [Int]) -> Int? {
    guard readings.count % 3 == 1 else { return nil }
    var answer: UInt = 0
    for bit in 0..<UInt.bitWidth {
        let mask = UInt(1) << bit
        var count = 0
        for value in readings where UInt(bitPattern: value) & mask != 0 {
            count += 1
        }
        if count % 3 == 1 { answer |= mask }
    }
    return Int(bitPattern: answer)
}
assert(unmatched([4, -7, 4, 4]) == -7)
assert(unmatched([0, 0, Int.min, 0]) == Int.min)
```

**Why doesn't XOR work?** Three copies XOR to one copy. Bit-pattern conversion preserves the sign bit. The length check alone cannot prove the frequency promise. If data is untrusted, count occurrences and validate them explicitly. O(n × word width) time and O(1) extra space.

---

**Check yourself** — Why does choosing the largest coin first fail for six with denominations one, three and four?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Lists, trees and graphs](traversal.md) · [Next · Human Interface Guidelines](interface.md)
