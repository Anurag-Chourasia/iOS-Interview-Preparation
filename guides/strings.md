# Strings, windows and stacks

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Browse the coding problems](coding.md)

Ask what counts as a character before choosing an algorithm. The examples use Swift Character values unless a narrower contract is stated. Complexity counts character operations with bounded-size graphemes and expected constant-time dictionary access. Each Swift block stands alone.

## Reverse a display name

**What should stay intact?** Reverse extended grapheme clusters. Reversing UTF-8 bytes can destroy a single scalar. Reversing scalars can separate accents or split joined emoji.

```swift
func backwards(_ text: String) -> String {
    String(text.reversed())
}
assert(backwards("Ae\u{301}👩🏽‍💻") == "👩🏽‍💻éA")
assert(backwards("") == "")
```

**Will reversing twice always restore the input?** Adjacent scalars can form new grapheme boundaries after reordering. A leading combining mark moved behind a letter can attach to it. If original segmentation matters, preserve a sequence of tokens. O(n) time and O(n) result storage.

## Read a badge both ways

**Should punctuation and case matter?** Here the input contract is ASCII. Ignore punctuation and spaces, keep digits, and compare letters case-insensitively. Reject non-ASCII input explicitly instead of silently deleting names.

```swift
func mirrored(_ badge: String) -> Bool? {
    guard badge.utf8.allSatisfy({ $0 < 128 }) else { return nil }
    let a = Array(badge.lowercased().filter { $0.isLetter || $0.isNumber })
    var i = 0
    var j = a.count - 1
    while i < j {
        if a[i] != a[j] { return false }
        i += 1
        j -= 1
    }
    return true
}
assert(mirrored("A-7 a") == true)
assert(mirrored("1a") == false)
assert(mirrored("Été") == nil)
```

**What about a string of punctuation?** Its normalized form is empty, which this definition accepts. A badge validator might require at least one symbol. O(n) time and space. Two pointers over the original ASCII bytes can avoid the normalized copy.

## Same tiles in another order

**Do two names contain the same characters with the same counts?** Imagine returning letter tiles to a box. A missing tile fails immediately. Leftover tiles also fail.

```swift
func sameTiles(_ a: String, _ b: String) -> Bool {
    var stock: [Character: Int] = [:]
    for c in a { stock[c, default: 0] += 1 }
    for c in b {
        guard let count = stock[c] else { return false }
        if count == 1 { stock.removeValue(forKey: c) }
        else { stock[c] = count - 1 }
    }
    return stock.isEmpty
}
assert(sameTiles("tea", "eat"))
assert(!sameTiles("aab", "abb"))
assert(!sameTiles("tea", "te"))
```

**Why does a set fail?** Both repeated-letter examples have the same distinct symbols. Multiplicity carries information. O(n + m) expected time and O(u) space for u different symbols.

## Group rearranged names

**How would you find every anagram family without comparing every pair?** Sort each word's tiles into a canonical key. Remember the output position of the first member to preserve input order.

```swift
func families(_ words: [String]) -> [[String]] {
    var index: [[Character]: Int] = [:]
    var result: [[String]] = []
    for word in words {
        let key = word.sorted()
        if let slot = index[key] { result[slot].append(word) }
        else {
            index[key] = result.count
            result.append([word])
        }
    }
    return result
}
assert(families(["tea", "arc", "eat", "tea"]) == [["tea", "eat", "tea"], ["arc"]])
```

**Why keep a character array as the key?** Joining sorted characters can introduce new grapheme boundaries. For a fixed lowercase English alphabet, a 26-count vector avoids sorting. For n words of length at most k, sorting costs O(nk log k) for k ≥ 2 and keys occupy O(nk) space in the worst case.

## Longest stretch without repetition

**How far left can a window extend?** Keep the index after the last conflicting character. The left edge only advances.

```swift
func uniqueLength(_ text: String) -> Int {
    var after: [Character: Int] = [:]
    var start = 0
    var best = 0
    for (i, c) in text.enumerated() {
        start = max(start, after[c] ?? 0)
        after[c] = i + 1
        best = max(best, i + 1 - start)
    }
    return best
}
assert(uniqueLength("abba") == 2)
assert(uniqueLength("🙂a🙂b") == 3)
```

**Why take the maximum?** In “abba”, the second b pushes start to 2. The first a ended at 1. Moving back to 1 would admit both b characters. Expected O(n) time and O(u) space.

## Shortest stretch containing a request

**Find the shortest substring covering all requested tiles, repeats included.** Count missing copies, expand until none are missing, then shrink until removing another character breaks coverage. A negative balance means surplus.

```swift
func covering(_ text: String, _ request: String) -> String? {
    if request.isEmpty { return "" }
    let a = Array(text)
    var debt: [Character: Int] = [:]
    for c in request { debt[c, default: 0] += 1 }
    var missing = request.count
    var start = 0
    var best: Range<Int>?
    for (end, c) in a.enumerated() {
        if let count = debt[c] {
            if count > 0 { missing -= 1 }
            debt[c] = count - 1
        }
        while missing == 0 {
            let span = start..<(end + 1)
            if span.count < (best?.count ?? Int.max) { best = span }
            let outgoing = a[start]
            if let count = debt[outgoing] {
                debt[outgoing] = count + 1
                if count == 0 { missing += 1 }
            }
            start += 1
        }
    }
    return best.map { String(a[$0]) }
}
assert(covering("BAACAB", "AAB") == "BAA")
assert(covering("AB", "AAB") == nil)
assert(covering("XX", "") == "")
```

**Why is the nested loop linear?** Each edge moves forward at most n times. A tile leaving a surplus does not create a deficit. Saving the best range avoids repeatedly copying large candidate strings. O(n + m) expected time and O(n + u) space including the character array.

## Close brackets in order

**Can counting opening and closing brackets prove validity?** A stack remembers which box you opened last. Store the exact closing symbol expected next. Reject other characters for this bracket-only grammar.

```swift
func nested(_ input: String) -> Bool {
    let pairs: [Character: Character] = ["(": ")", "[": "]", "{": "}"]
    var stack: [Character] = []
    for c in input {
        if let closer = pairs[c] { stack.append(closer) }
        else if stack.popLast() != c { return false }
    }
    return stack.isEmpty
}
assert(nested("([]){}"))
assert(!nested("([)]"))
assert(!nested("("))
```

**Where does the count approach fail?** In “([)]” the totals balance but the first closing parenthesis tries to close the outer box too early. Real source code also needs lexical handling for strings and comments. O(n) time and O(depth) stack space.

## A minimum that survives undo

**How can pop restore the previous minimum in constant time?** Write a second number on each plate in a stack. It records the smallest value among that plate and those beneath it.

```swift
struct MinimumStack {
    private var items: [(value: Int, least: Int)] = []
    var minimum: Int? { items.last?.least }
    var top: Int? { items.last?.value }
    mutating func push(_ value: Int) {
        items.append((value, min(value, minimum ?? value)))
    }
    mutating func pop() -> Int? { items.popLast()?.value }
}
var stack = MinimumStack()
for value in [8, 2, 2] { stack.push(value) }
let removed = stack.pop()
assert(removed == 2 && stack.minimum == 2)
_ = stack.pop()
assert(stack.minimum == 8 && stack.top == 8)
```

**What breaks with a single minimum variable?** After popping the last 2 you have forgotten the 8. Duplicate minima also break a second stack that records only strictly smaller values without counts. O(1) lookup and amortized O(1) updates with uniquely owned storage, O(n) space.

## Evaluate a postfix receipt

**Read numbers and binary operators in reverse Polish notation.** Pop the right operand first. A valid expression leaves exactly one result. Reject missing operands, unknown tokens, overflow and division by zero.

```swift
func calculate(_ tokens: [String]) -> Int? {
    var values: [Int] = []
    for token in tokens {
        if let number = Int(token) {
            values.append(number)
            continue
        }
        guard let rhs = values.popLast(), let lhs = values.popLast() else { return nil }
        let result: (partialValue: Int, overflow: Bool)
        switch token {
        case "+": result = lhs.addingReportingOverflow(rhs)
        case "-": result = lhs.subtractingReportingOverflow(rhs)
        case "*": result = lhs.multipliedReportingOverflow(by: rhs)
        case "/": result = lhs.dividedReportingOverflow(by: rhs)
        default: return nil
        }
        guard !result.overflow else { return nil }
        values.append(result.partialValue)
    }
    return values.count == 1 ? values.last : nil
}
assert(calculate(["10","3","-","2","/"]) == 3)
assert(calculate(["1","0","/"]) == nil)
assert(calculate([String(Int.min),"-1","/"]) == nil)
assert(calculate(["2","3"]) == nil)
```

**Why test subtraction?** Addition hides reversed operands. Here 10 − 3 leaves 7, then integer division gives 3. For bounded-size tokens, O(n) time and O(n) space. Use typed errors if the caller needs to distinguish malformed input from arithmetic failure.

---

**Check yourself** — Trace the left edge of the unique-character window through abba. Why can it never move backward?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Arrays and search](arrays.md) · [Next · Lists, trees and graphs](traversal.md)
