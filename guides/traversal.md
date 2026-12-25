# Following links without getting lost

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Browse the coding problems](coding.md)

A route map can revisit a station. Two stations can also share a name. Decide whether you need identity, value equality or a visit count before writing the loop. Each Swift example is independent.

## Reverse a chain

**Can you reverse a singly linked list without an extra list?** Imagine turning around a row of signposts. Read the next destination before turning the current sign. The prefix already points backward and the remaining suffix still points forward.

```swift
final class Link {
    let value: Int
    var next: Link?
    init(_ value: Int) { self.value = value }
}
func reverse(_ head: Link?) -> Link? {
    var previous: Link?
    var current = head
    while let node = current {
        let next = node.next
        node.next = previous
        previous = node
        current = next
    }
    return previous
}
let first = Link(1)
let last = Link(2)
first.next = last
let head = reverse(first)
assert(head === last && last.next === first && first.next == nil)
```

**Who else sees the change?** Anyone holding the old head now sees a tail. Require an acyclic list and permission to mutate the nodes. O(n) time and O(1) auxiliary space.

## Detect a repeated node

**Can two stops with the same name prove a route loops?** Only a repeated object proves a loop. Picture a ticket inspector stamping each station's unique ID. Finding an existing stamp ends the search even when the route has no final station.

```swift
final class Station {
    let name: String
    var next: Station?
    init(_ name: String) { self.name = name }
}

func hasCycle(_ first: Station?) -> Bool {
    var seen = Set<ObjectIdentifier>()
    var current = first
    while let node = current {
        if !seen.insert(ObjectIdentifier(node)).inserted { return true }
        current = node.next
    }
    return false
}

assert(!hasCycle(nil))
let first = Station("Central")
let second = Station("Central")
first.next = second
assert(!hasCycle(first))
second.next = second
assert(hasCycle(first))
second.next = first
assert(hasCycle(first))
second.next = nil
```

**What if stamps cost too much memory?** For n distinct reachable nodes this takes expected O(n) time and O(n) space. Compare two walkers instead. The next exercise also finds the entrance with O(1) extra space.

## Find a loop and its entrance

**Can you find the first node on a loop without storing the route?** First find a meeting point. One walker advances twice as quickly. On a cycle the gap changes by one step per turn modulo the cycle length, so eventually they meet. A fast walker reaching the end rules out a loop.

```swift
final class Stop {
    let name: String
    var next: Stop?
    init(_ name: String) { self.name = name }
}
func meeting(_ head: Stop?) -> Stop? {
    var slow = head
    var fast = head
    while let hop = fast?.next {
        slow = slow?.next
        fast = hop.next
        if let slow, slow === fast { return slow }
    }
    return nil
}
func entrance(_ head: Stop?) -> Stop? {
    guard var runner = meeting(head), var walker = head else { return nil }
    while runner !== walker {
        guard let a = runner.next, let b = walker.next else { return nil }
        runner = a
        walker = b
    }
    return walker
}
let a = Stop("Gate")
let b = Stop("Gate")
let c = Stop("Exit")
a.next = b
b.next = c
assert(meeting(a) == nil)
c.next = b
assert(meeting(a) != nil && entrance(a) === b)
c.next = nil
```

**Why restart one walker at the head?** Suppose the slow walker took t steps to the meeting. The extra t steps taken by the fast walker are whole laps. If the entrance is d steps from the start, moving d more steps from the meeting lands at the same place as walking d from the start. The walkers first coincide at the entrance. Both phases together take O(n) time and O(1) space.

**Why disconnect the last link?** The strong cycle would survive after all outside owners disappear. Equality by station name would also falsely identify a loop before it exists. Use `===` for identity.

## Merge two sorted queues

**Two queues are sorted by arrival minute. Can you serve everyone in order?** Compare only their fronts. Move the earlier node to the result and advance that queue. On a tie this implementation favors the first queue.

```swift
final class Entry {
    let minute: Int
    var next: Entry?
    init(_ minute: Int) { self.minute = minute }
}
func combine(_ first: Entry?, _ second: Entry?) -> Entry? {
    let marker = Entry(0)
    var tail = marker
    var a = first
    var b = second
    while let x = a, let y = b {
        if x.minute <= y.minute {
            a = x.next
            tail.next = x
            tail = x
        } else {
            b = y.next
            tail.next = y
            tail = y
        }
    }
    tail.next = a ?? b
    return marker.next
}
let a = Entry(2)
let b = Entry(2)
let c = Entry(7)
a.next = c
let head = combine(a, b)
assert(head === a && a.next === b && b.next === c)
```

**What if the lists share a tail?** Relinking the same node twice can create a cycle. Require disjoint acyclic inputs or use a different ownership model. Worst-case O(n + m) time and O(1) extra storage.

## Measure tree depth

**How many nodes are on the longest path from the root to a leaf?** An empty tree contributes zero. Each occupied floor adds one above its deeper branch.

```swift
indirect enum Branch {
    case empty
    case node(Branch, Branch)
}
func depth(_ tree: Branch) -> Int {
    switch tree {
    case .empty: return 0
    case let .node(left, right): return 1 + max(depth(left), depth(right))
    }
}
assert(depth(.empty) == 0)
assert(depth(.node(.empty, .node(.empty, .empty))) == 2)
```

**Where does recursion break?** A skewed tree can exhaust the call stack. Use an explicit stack of nodes and depths for untrusted depth. O(n) time and O(h) call stack for height h. Clarify whether the interviewer counts edges or nodes.

## Read a tree in order

**How can you visit left, node, right without recursion?** Leave a bookmark at each ancestor on the way down its left branch. Popping means its left subtree is complete.

```swift
final class Page {
    let number: Int
    var left: Page?
    var right: Page?
    init(_ number: Int) { self.number = number }
}
func inorder(_ root: Page?) -> [Int] {
    var pending: [Page] = []
    var cursor = root
    var output: [Int] = []
    while cursor != nil || !pending.isEmpty {
        while let node = cursor {
            pending.append(node)
            cursor = node.left
        }
        let node = pending.removeLast()
        output.append(node.number)
        cursor = node.right
    }
    return output
}
let root = Page(3)
root.left = Page(5)
root.right = Page(1)
assert(inorder(root) == [5, 3, 1])
```

**Should the numbers be sorted?** Only if the tree satisfies the binary search tree ordering invariant. Each node enters and leaves the stack once. O(n) time and O(h) working space beyond the output.

## Read a tree by level

**How do you keep children out of the current row?** Photograph everyone on one floor before taking the elevator. Build the next floor separately.

```swift
final class Desk {
    let number: Int
    var left: Desk?
    var right: Desk?
    init(_ number: Int) { self.number = number }
}
func rows(_ root: Desk?) -> [[Int]] {
    guard let root else { return [] }
    var level = [root]
    var output: [[Int]] = []
    while !level.isEmpty {
        output.append(level.map { $0.number })
        var next: [Desk] = []
        for desk in level {
            if let left = desk.left { next.append(left) }
            if let right = desk.right { next.append(right) }
        }
        level = next
    }
    return output
}
let root = Desk(8)
root.left = Desk(1)
root.right = Desk(2)
root.left?.right = Desk(3)
assert(rows(root) == [[8], [1, 2], [3]])
```

**Why avoid repeatedly removing the first element of an Array?** Shifting the remaining queue can make a wide traversal quadratic. These two frontiers use O(w) working space for maximum width w and O(n) time.

## Count islands

**How many connected land masses appear on a grid?** Land connects horizontally and vertically. Start one flood fill for each unvisited land cell. Mark it when adding it to the stack, so two neighbors cannot enqueue the same cell.

```swift
func islands(_ map: [[Bool]]) -> Int {
    var land = map
    var count = 0
    for r in land.indices {
        for c in land[r].indices where land[r][c] {
            count += 1
            land[r][c] = false
            var todo = [(r, c)]
            while let (i, j) = todo.popLast() {
                for (x, y) in [(i-1,j), (i+1,j), (i,j-1), (i,j+1)] {
                    guard land.indices.contains(x), land[x].indices.contains(y),
                          land[x][y] else { continue }
                    land[x][y] = false
                    todo.append((x, y))
                }
            }
        }
    }
    return count
}
assert(islands([[true, false], [false, true]]) == 2)
assert(islands([[true, true], [true], [], [true]]) == 2)
```

**What changed when diagonal roads were built?** Add the four diagonal offsets and the first example becomes one island. Using the destination row's bounds also supports uneven rows. O(cells + rows) time and worst-case space including the copied map.

## Clone a graph

**Can copying a station twice break the route?** A graph copy must preserve shared destinations, duplicate edges and loops. Create a clone on first discovery, register it by object identity, then wire its outgoing edges.

```swift
final class Station {
    let label: String
    var links: [Station] = []
    init(_ label: String) { self.label = label }
}
func copyRoute(_ root: Station) -> Station {
    let start = Station(root.label)
    var copies = [ObjectIdentifier(root): start]
    var todo = [(root, start)]
    while let (source, target) = todo.popLast() {
        for neighbor in source.links {
            let key = ObjectIdentifier(neighbor)
            if let known = copies[key] {
                target.links.append(known)
            } else {
                let fresh = Station(neighbor.label)
                copies[key] = fresh
                todo.append((neighbor, fresh))
                target.links.append(fresh)
            }
        }
    }
    return start
}
let gate = Station("A")
let exit = Station("A")
gate.links = [gate, exit, exit]
let clone = copyRoute(gate)
assert(clone !== gate && clone.links[0] === clone)
assert(clone.links[1] === clone.links[2] && clone.links[1] !== exit)
gate.links = []
clone.links = []
```

**What would you change for a real map?** A graph owner can store nodes by ID and represent edges as IDs to avoid ARC cycles. Only nodes reachable from the supplied root are cloned. Expected O(V + E) time and O(V) working space in addition to the new graph.

## Schedule prerequisites

**Can every course finish?** A pair (a, b) means a must finish before b. Count incoming prerequisites. Start courses with none, then remove their outgoing obligations. If no course is ready while some remain, the remaining graph contains a cycle.

```swift
func possible(_ count: Int, _ edges: [(Int, Int)]) -> Bool {
    guard count >= 0 else { return false }
    var dependents = Array(repeating: [Int](), count: count)
    var needed = Array(repeating: 0, count: count)
    for (a, b) in edges {
        guard needed.indices.contains(a), needed.indices.contains(b) else { return false }
        dependents[a].append(b)
        needed[b] += 1
    }
    var ready = needed.indices.filter { needed[$0] == 0 }
    var finished = 0
    while let a = ready.popLast() {
        finished += 1
        for b in dependents[a] {
            needed[b] -= 1
            if needed[b] == 0 { ready.append(b) }
        }
    }
    return finished == count
}
assert(possible(4, [(0,2), (1,2)]))
assert(!possible(3, [(1,2), (2,1)]))
assert(!possible(1, [(0,0)]))
```

**Must the ready list be FIFO?** Any ready course is valid for feasibility. A priority queue helps if you need the smallest available ID first. A blocked course may simply depend on a cycle, so reporting every blocked course as a cycle member would misdiagnose the problem. O(V + E) time and space.

---

**Check yourself** — Two nodes have identical labels. How do you prove a loop exists without confusing value and identity?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Strings and stacks](strings.md) · [Next · Dynamic programming and windows](state.md)
