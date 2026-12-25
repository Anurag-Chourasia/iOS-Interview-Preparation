# The list still stutters at 60 FPS

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#performance)

One tester reports a frozen scroll just after the first restaurant appears. Another sends a screenshot of a healthy frame-rate counter. **Can both be right?** Yes. A short hitch can disappear inside an average. Find the interval the customer actually experienced.

## Start with a trace

**How would you use Instruments?** Pick one repeatable gesture, a fixed data set and a representative device. Use a release-like build with symbols. Mark the start and end of the interaction, capture the hitch and inspect that interval. Compare the same action after one change. Record thermal conditions, refresh mode, cache state and network setup.

**What does a frame meter miss?** Frame rate reports how frequently frames arrive over a window. Frame pacing describes the intervals between them. At a fixed 60 Hz, a display interval is about 16.7 ms. At 120 Hz it is about 8.3 ms. The app shares that interval with other rendering work. Adaptive refresh makes a fixed target an approximation.

```swift
func lateIntervals(_ intervals: [Double], target: Double) -> [Int] {
    precondition(target > 0)
    return intervals.indices.filter { intervals[$0] > target }
}
let regular = [16.0, 16, 16, 16]
let uneven = [8.0, 8, 8, 40]
assert(regular.reduce(0, +) == uneven.reduce(0, +))
assert(lateIntervals(regular, target: 17).isEmpty)
assert(lateIntervals(uneven, target: 17) == [3])
```

This is a synthetic timing exercise, not a hardware trace. On device inspect the animation hitch timeline, display cadence and main-thread work. A display-link callback can estimate timing but does not prove the compositor presented a particular frame.

**How do you locate CPU cost?** Time Profiler samples call stacks. Restrict the time range and thread, invert the call tree where helpful and distinguish total time from self time. Many samples in a parent method may reflect an expensive child. A long delay with few samples suggests waiting or a rendering bottleneck. Check thread states, file activity and GPU work before rewriting Swift loops.

**What if CPU use rises with every visit?** Compare allocations across repeated presentations. Look for surviving controllers, subscriptions and buffers. Leaks can flag unreachable allocations. Memory Graph can expose objects still reachable through long-lived owners. Follow the [menu investigation](memory.md#separate-a-leak-from-a-peak) and separate peak memory from persistent growth.

## Move work without hiding it

**What is a fast launch?** Define a visible milestone and a useful one. A static shell may appear immediately while the first tap waits for a synchronous import. Separate cold process launch, warm launch and resuming a scene. Trace pre-main work, framework loading, application initialization and first content.

**How do you shorten the critical path?** Start only dependencies needed for the initial scene. Defer optional SDK work and load expensive content when the feature needs it. Measure the first visit to that feature. Deferral can transfer the delay directly from launch to the first tap.

**Can splitting code reduce download size?** Separating features into modules can reduce build coupling and isolate optional work. Merely creating more frameworks need not shrink an installed app and may add load cost. Inspect a thinned release estimate, executable contributions and duplicated assets. Remove unused dependencies, verify release linking and move optional data to a supported asset-delivery mechanism. Preserve production symbols for analysis.

## Keep work ahead of the finger

**Why are thumbnails slow on fast Wi-Fi?** A transfer can complete before its compressed data has been decoded or scaled. Request the right pixel dimensions, downsample off the main actor, coalesce duplicate requests and cache under account, resource version, target size and transformation.

**What is progressive loading?** A compatible incremental decoder can produce a coarse preview from partial data and refine it as more arrives. A small separate thumbnail followed by a final image is another strategy. Limit update frequency, preserve aspect ratio and stop stale work. Repeatedly decoding a large partial image on every packet can raise CPU cost more than the perceived gain.

**How far ahead should prefetch run?** Use table or collection prefetch callbacks as hints. Convert index paths to stable IDs while the snapshot is current. Give visible items priority, bound concurrent work and cancel unnecessary interests as scrolling reverses. A visible row must still start a load when prefetch never ran. A worker queue does not confer permission to run after app suspension.

**Why did a height cache break after a font change?** The answer depends on width, text size, localizations, expansion and content revision. Caching by index path treats yesterday's occupant as today's row. Prefer self-sizing cells unless measured layout cost warrants maintaining another cache.

```swift
struct HeightKey: Hashable {
    let item: Int
    let widthInPixels: Int
    let textSize: String
    let revision: Int
}
let normal = HeightKey(item: 7, widthInPixels: 640, textSize: "M", revision: 1)
let large = HeightKey(item: 7, widthInPixels: 640, textSize: "XL", revision: 1)
let heights = [normal: 52]
assert(heights[large] == nil)
```

This key assumes locale and other styling remain constant within the cache lifetime. Invalidate on changes or extend the key. Compare scrolling cost, hit rate and maximum retained memory. A cache with few hits can consume memory while slowing every lookup.

## Spend fewer wakeups

**Why did the battery regress while response time improved?** A timer that wakes the phone to fetch unchanged data can make the next response feel instant. Compare the work performed per useful update. Inspect CPU time, networking, location use, display work and wakeups with the energy and power tools available for your Xcode and device. Older interviews may call this Energy Log.

**How do I reduce request cost?** Reuse a URLSession for compatible policies so the loading system can reuse eligible connections. Respect cache validators, fetch fewer fields, avoid unnecessary polling and stop speculative work when the feature closes. Connection reuse depends on endpoint, protocol and configuration. Do not promise that all requests share one socket.

**Should every request go in a batch?** Imagine a courier waiting for ten envelopes. The trip may cost less, but the first envelope waits. Bound both batch size and wait time. Partition by authorization and destination. Track individual outcomes. Retrying an entire mixed-success batch can duplicate writes.

```swift
enum Outcome { case accepted, retryLater, rejected }
func eligibleForRetry(_ outcomes: [Int: Outcome]) -> [Int] {
    outcomes.compactMap { id, status in
        status == .retryLater ? id : nil
    }.sorted()
}
let replies: [Int: Outcome] = [1: .accepted, 2: .retryLater, 3: .rejected]
assert(eligibleForRetry(replies) == [2])
```

This assumes the service supplied a definite result for each entry. An unknown write needs reconciliation and a stable operation ID. Validate assumptions about batch latency, battery impact and total bytes on the same workload.

## Make database work visible

**Why is an indexed screen still slow?** An index helps a compatible query, but the screen may spend most of its time materializing objects, following relationships or applying thousands of UI changes. Inspect the actual filter and sort pattern. Index frequent selective searches through the model's fetch indexes when using Core Data. A direct SQLite client can inspect its own query plan. Extra indexes cost write time and storage.

**What does NSFetchedResultsController contribute?** It tracks an ordered fetch in a context and reports changes for display. Use deterministic sort descriptors, ensure a section key agrees with sort order, and process changes through one coherent UI update path. Merge background saves into the observed context. A persistent fetched-results cache must be managed when the fetch changes.

**How do you import ten thousand records?** Resolve duplicates and write in bounded batches on a private context. Evaluate store-level batch operations when appropriate. Merge affected IDs or refresh the UI context. Compare save duration, peak memory and UI responsiveness. Avoid refetching the whole screen for each row.

**When would you denormalize?** A list may repeatedly count unread messages across thousands of related records. A stored unread count can make reads cheaper, but inserts, deletes, migration and synchronization must maintain the count. Keep a repair query and compare against the authoritative records. If writes dominate, the extra maintenance may outweigh the saved reads.

## Report the decision

Give the interviewer a baseline, a trace tied to the symptom, one intervention, a repeat measurement and a guardrail. For a thumbnail cache that guardrail might be peak memory on the lowest supported device. If the result is synthetic, say so.

See [launch performance](https://developer.apple.com/documentation/xcode/reducing-your-app-s-launch-time), [table prefetching](https://developer.apple.com/documentation/uikit/uitableviewdatasourceprefetching), [fetched results](https://developer.apple.com/documentation/coredata/nsfetchedresultscontroller) and [shipping performance](https://developer.apple.com/documentation/xcode/analyzing-the-performance-of-your-shipping-app).

---

**Check yourself** — Two frame traces have equal averages. Which measurement exposes the visible pause?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Debugging](debugging.md) · [Next · Security](security.md)
