import Testing

// Fixed-size min-heap for a stream of scores. Equal scores occupy separate slots.
// For distinct error codes, count codes first and add a deterministic tie-breaker.
private func leaders(_ stream: [Int], k: Int) -> [Int] {
    guard k > 0 else { return [] }
    var heap: [Int] = []
    for score in stream {
        if heap.count < k {
            heap.append(score)
            var child = heap.count - 1
            while child > 0 {
                let parent = (child - 1) / 2
                guard heap[child] < heap[parent] else { break }
                heap.swapAt(child, parent)
                child = parent
            }
        } else if score > heap[0] {
            heap[0] = score
            var parent = 0
            while 2 * parent + 1 < heap.count {
                var child = 2 * parent + 1
                if child + 1 < heap.count && heap[child + 1] < heap[child] { child += 1 }
                guard heap[parent] > heap[child] else { break }
                heap.swapAt(parent, child)
                parent = child
            }
        }
    }
    return heap.sorted(by: >)
}

@Test(arguments: [0, 1, 2, 3, 8])
func checkAgainstSorting(k: Int) {
    for stream in [[], [5,2,7], [-3,1,7,7,4,2,-5], [1,2,3,4,5], [6,6,6]] as [[Int]] {
        #expect(leaders(stream, k: k) == Array(stream.sorted(by: >).prefix(k)))
    }
}

@Test func brokenThenFixed() {
    let values = [5]
    func pairExists(storeFirst: Bool) -> Bool {
        var seen = Set<Int>()
        for value in values {
            if storeFirst { seen.insert(value) }
            if seen.contains(10 - value) { return true }
            seen.insert(value)
        }
        return false
    }
    #expect(pairExists(storeFirst: true)) // Wrong answer reproduced on purpose.
    #expect(!pairExists(storeFirst: false))
}

@Test func staleCallbackAfterReuse() {
    struct Request: Equatable { let item: Int; let attempt: Int }
    let original = Request(item: 42, attempt: 1)
    let current = Request(item: 42, attempt: 3)
    #expect(original.item == current.item) // A naive guard accepts stale data.
    #expect(original != current)
}
