# Arrays and decisions you can prove

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Browse the coding problems](coding.md)

Practice each Swift block independently. Inputs use integers small enough for all intermediate arithmetic to fit in Int. If the interviewer removes that guarantee, discuss checked arithmetic before implementing the same solution. Hash table bounds below assume expected constant-time lookups. Space costs exclude returned output unless noted.

## Two receipts add to a refund

**Find two distinct positions whose values add to the target.** At the refund desk, look up the missing amount among receipts already scanned. Only then file the current receipt.

```swift
func refund(_ values: [Int], target: Int) -> [Int]? {
    var position: [Int: Int] = [:]
    for (i, value) in values.enumerated() {
        if let j = position[target - value] { return [j, i] }
        position[value] = i
    }
    return nil
}
assert(refund([7], target: 14) == nil)
assert(refund([7, 7], target: 14) == [0, 1])
```

**Why check first?** Inserting first would let a single 7 pair with itself. The table contains only earlier indices. Expected O(n) time and O(n) space. Returning every pair can require quadratic output when every value is 7.

## Duplicate scans

**Can you stop at the first repeated ID?** A gate records each badge as it enters. Set insertion tells you whether that badge was already inside.

```swift
func repeated(_ badges: [Int]) -> Int? {
    var seen = Set<Int>()
    for badge in badges where !seen.insert(badge).inserted { return badge }
    return nil
}
assert(repeated([9, 5, 5, 9]) == 5)
assert(repeated([]) == nil)
```

**Which duplicate wins?** This returns the first repeat encountered. The earliest original with a later duplicate is 9. Sorting loses the scan order. Expected O(n) time and O(n) space.

## Buy before selling

**What is the largest gain from at most one purchase and one later sale?** Keep the cheapest earlier quote. At each new quote, price a sale before updating the minimum.

```swift
func gain(_ prices: [Int]) -> Int {
    guard var cheapest = prices.first else { return 0 }
    var best = 0
    for price in prices.dropFirst() {
        best = max(best, price - cheapest)
        cheapest = min(cheapest, price)
    }
    return best
}
assert(gain([12, 3, 8, 1]) == 5)
assert(gain([5, 4, 3]) == 0)
```

**Why can't I subtract the global minimum from the maximum?** That buys at 1 after the 12 sale already happened. If a trade is mandatory, zero is also a wrong default for a falling market. O(n) time and O(1) space.

## Products with one item missing

**Give each station the product of all other readings without division.** Send a cart from the left carrying the product so far, then another from the right. Each station reads both carts before adding its own factor.

```swift
func excludingSelf(_ factors: [Int]) -> [Int] {
    var output = Array(repeating: 1, count: factors.count)
    var left = 1
    for i in factors.indices {
        output[i] = left
        left *= factors[i]
    }
    var right = 1
    for i in factors.indices.reversed() {
        output[i] *= right
        right *= factors[i]
    }
    return output
}
assert(excludingSelf([2, 0, 4]) == [0, 8, 0])
assert(excludingSelf([0, 5, 0]) == [0, 0, 0])
assert(excludingSelf([9]) == [1])
```

**Why 1 for one station?** The empty product is 1. Division fails with zero. Here both running products, including the full product, must fit. O(n) time and O(1) extra space beyond the result.

## Best uninterrupted stretch

**Which nonempty consecutive run has the highest total?** Each day either extends yesterday's best run ending there or starts a new run. Track the best ending here separately from the best anywhere.

```swift
func strongestRun(_ changes: [Int]) -> Int? {
    guard var ending = changes.first else { return nil }
    var best = ending
    for change in changes.dropFirst() {
        ending = max(change, ending + change)
        best = max(best, ending)
    }
    return best
}
assert(strongestRun([4, -7, 5, -2, 4]) == 7)
assert(strongestRun([-8, -2]) == -2)
assert(strongestRun([]) == nil)
```

**Why initialize from the first value?** Starting the answer at zero silently allows an empty run. In the first example the best ending totals are 4, −3, 5, 3 and 7. This is Kadane’s algorithm. O(n) time and O(1) space.

## Three entries balance

**Return unique value triples totaling zero.** Sort the ledger. Fix one entry and move two pointers across the remaining entries. When the total is negative, reducing the right value cannot help, so discard the left candidate.

```swift
func balanced(_ values: [Int]) -> [[Int]] {
    let a = values.sorted()
    var result: [[Int]] = []
    for i in a.indices {
        if i > 0 && a[i] == a[i - 1] { continue }
        var l = i + 1
        var r = a.count - 1
        while l < r {
            let sum = a[i] + a[l] + a[r]
            if sum < 0 { l += 1 }
            else if sum > 0 { r -= 1 }
            else {
                result.append([a[i], a[l], a[r]])
                let used = a[l]
                while l < r && a[l] == used { l += 1 }
                r -= 1
            }
        }
    }
    return result
}
assert(balanced([0, 0, 0, 0]) == [[0, 0, 0]])
assert(balanced([2, -1, -1, 0, 1]) == [[-1, -1, 2], [-1, 0, 1]])
```

**Why skip equal left values after a match?** The fixed value and left value determine the required right value. More copies would repeat the same triple. Counting index triples would require different logic. O(n²) time and O(n) working storage including the sorted copy.

## Two walls form a tank

**Choose two vertical walls for the largest rectangular capacity.** Their distance is the width. The lower wall is where water spills. Keep nonnegative heights and unit spacing.

```swift
func capacity(_ heights: [Int]) -> Int {
    var left = 0
    var right = heights.count - 1
    var best = 0
    while left < right {
        best = max(best, (right - left) * min(heights[left], heights[right]))
        if heights[left] <= heights[right] { left += 1 }
        else { right -= 1 }
    }
    return best
}
assert(capacity([2, 8, 1, 8, 3]) == 16)
assert(capacity([]) == 0)
```

**Why discard the lower wall?** Any narrower pair keeping that wall has the same height ceiling or worse. When equal, either end can go. O(n) time and O(1) space.

## Rain above a skyline

**How much water stays above all bars after rain?** This time every bar occupies space. Above each bar the waterline is the lower of the tallest walls on either side. Build a left skyline, then scan back with a running right wall.

```swift
func rain(_ bars: [Int]) -> Int {
    var skyline: [Int] = []
    for h in bars { skyline.append(max(skyline.last ?? 0, h)) }
    var right = 0
    var total = 0
    for i in bars.indices.reversed() {
        right = max(right, bars[i])
        total += min(skyline[i], right) - bars[i]
    }
    return total
}
assert(rain([3, 0, 2, 0, 4]) == 7)
assert(rain([1, 2, 3]) == 0)
```

**Could the previous tank formula work here?** It would count the solid middle bar. The three interior depths are 3, 1 and 3. O(n) time and O(n) space. To save space, process the side with the lower running maximum once the other side is known to support it.

## Merge booking intervals

**Combine overlapping closed intervals, including shared endpoints.** Sort by start. Only the last merged interval can still reach the next booking.

```swift
func merged(_ bookings: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
    var result: [ClosedRange<Int>] = []
    for next in bookings.sorted(by: { $0.lowerBound < $1.lowerBound }) {
        if let last = result.last, next.lowerBound <= last.upperBound {
            result[result.count - 1] = last.lowerBound...max(last.upperBound, next.upperBound)
        } else {
            result.append(next)
        }
    }
    return result
}
assert(merged([5...8, 1...5, 2...3, 10...11]) == [1...8, 10...11])
```

**What breaks with real room bookings?** Half-open bookings allow a new guest at the previous checkout time. Use half-open ranges and strict overlap if those bookings must remain separate. Never shrink the end when an interval is nested. O(n log n) time and O(n) space for sorting a copy.

## Rotate a duty roster

**Move everyone right by k positions, in place.** Reverse the whole queue, then restore order within the two groups. A right rotation of two sends ABCDE through EDCBA to DEABC.

```swift
func rotate(_ a: inout [Int], by k: Int) {
    guard !a.isEmpty else { return }
    let remainder = k % a.count
    let split = remainder < 0 ? remainder + a.count : remainder
    guard split != 0 else { return }
    func flip(_ start: Int, _ end: Int) {
        var i = start
        var j = end - 1
        while i < j {
            a.swapAt(i, j)
            i += 1
            j -= 1
        }
    }
    flip(0, a.count)
    flip(0, split)
    flip(split, a.count)
}
var roster = [1, 2, 3, 4, 5]
rotate(&roster, by: 7)
assert(roster == [4, 5, 1, 2, 3])
rotate(&roster, by: -2)
assert(roster == [1, 2, 3, 4, 5])
```

**Does in-place guarantee no allocation?** The algorithm needs O(1) auxiliary space on a uniquely owned array. Swift may copy shared storage on the first write. O(n) time. Guard the empty array before taking a remainder.

## Find the earliest match

**Find the first price equal to a target in sorted data.** Maintain a half-open search range. Everything before the lower bound is strictly smaller. Everything at or beyond the upper bound is at least the target.

```swift
func firstMatch(_ sorted: [Int], _ target: Int) -> Int? {
    var low = 0
    var high = sorted.count
    while low < high {
        let mid = low + (high - low) / 2
        if sorted[mid] < target { low = mid + 1 }
        else { high = mid }
    }
    return low < sorted.count && sorted[low] == target ? low : nil
}
assert(firstMatch([2, 3, 3, 3], 3) == 1)
assert(firstMatch([2, 3], 4) == nil)
assert(firstMatch([], 1) == nil)
```

**Why keep searching after equality?** The midpoint might be the third match. At termination the insertion position can equal the array count, so check bounds before reading. O(log n) time on a sorted array and O(1) space. Sorting a fresh input for one lookup costs more than scanning it.

---

**Check yourself** — Explain why checking for a complement after inserting the current element can produce a false match.

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Coding practice](coding.md) · [Next · Strings and stacks](strings.md)
