# The menu that gets heavier every time you open it

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#memory-management)

A restaurant list scrolls smoothly at launch. Open a menu, scroll its photos, close it and repeat. By the fifth visit the app stutters. The memory graph climbs. **Which observation would convince you there is a leak?**

Start with three competing explanations. Menus survive after dismissal, decoded images accumulate in a legitimate cache, or temporary allocations spike while a screen is in use. They can occur together. The examples below run independently.

## Draw the owners

**What does ARC count?** The compiler introduces and optimizes ownership operations for reference-counted objects. A strong reference keeps an instance alive. After its last strong owner releases it, the instance can deinitialize. A weak reference does not keep it alive and clears automatically. Counting source-level assignments will not tell you the runtime retain count.

**Why did my controller survive a pop?** A parent might still hold it, a long-running task might capture it, or the controller might own a loader whose delegate or callback points back strongly. Look for the incoming edge that lasts longer than the feature. A retain cycle describes a shape in the ownership graph. A leak describes memory you can no longer reclaim through the intended lifecycle. A growing global dictionary can waste memory even while every entry remains reachable.

```swift
protocol MenuDelegate: AnyObject {
    func didLoad()
}

final class Loader {
    weak var delegate: (any MenuDelegate)?
    var completion: (() -> Void)?
}

final class Menu: MenuDelegate {
    let loader = Loader()
    var events = 0
    func didLoad() { events += 1 }
    func start() {
        loader.delegate = self
        loader.completion = { [weak self] in self?.didLoad() }
    }
    deinit { print("Menu released") }
}

func closeMenu() -> Loader {
    let menu = Menu()
    menu.start()
    menu.loader.completion?()
    assert(menu.events == 1)
    return menu.loader
}
let loader = closeMenu()
assert(loader.delegate == nil)
loader.completion?()
```

**Try breaking it twice.** First remove `weak` from the delegate. Then restore it and capture `self` strongly in the closure. Each change alone keeps the menu alive. A weak delegate needs a separate owner for as long as callbacks matter.

**Should I cancel everything in deinit?** If a task keeps the owner alive, deinit may never get a turn. Stop subscriptions and unneeded transfers when the feature ends. Distinguish a temporary cover from a permanent removal. A tab can outlive its visibility. Use deinit to release remaining resources and to observe lifetime in a controlled test.

## Separate a leak from a peak

**What would you actually do in Xcode?** On a representative device, use the same menu and scroll distance each time. Start after the first warm visit. Mark a generation in Allocations, repeat the interaction, let callbacks settle, then mark another. Compare persistent counts by class and inspect allocation stacks.

| Observation | Next check | What could fool you |
|---|---|---|
| One additional Menu survives each dismissal | Pause and inspect incoming references in Memory Graph | A navigation stack intentionally holds a covered screen |
| Menus disappear but image buffers grow | Repeat with the cache bypassed and inspect decoded dimensions | Allocator pages may remain resident after objects die |
| The Leaks instrument reports an allocation | Inspect its allocation history and ownership | A clean scan can miss unwanted objects still reachable from a root |
| A crash follows messaging an old Objective-C object | Reproduce under Zombies to identify the deallocated receiver | Zombies intentionally keep diagnostic objects around, distorting memory measurements |

**Why can a function returning leave memory behind?** A stack frame holds call-local execution state. Heap storage can outlive that call through references. A struct can live inside a heap object and an array value can refer to a separate buffer. Compiler optimizations can also eliminate allocations. The struct/class distinction alone cannot predict an allocation trace.

**When does an autorelease pool help?** Some Foundation and Objective-C calls produce temporary objects whose releases are deferred to a pool drain. A long import loop can accumulate them. Scope a pool around one synchronous batch on the worker processing the data.

```swift
import Foundation

func byteCounts(_ rows: [String]) -> [Int] {
    rows.map { row in
        autoreleasepool {
            (row as NSString).lengthOfBytes(using: String.Encoding.utf8.rawValue)
        }
    }
}
assert(byteCounts(["a", "é"]) == [1, 2])
```

This shows the boundary. Profile the actual import with and without it. Keeping every parsed object in a results array defeats the intended reduction. A pool cannot release an object another owner still needs.

## Budget the pixels

**Why does a small download consume so much memory?** A compressed photo is a folded poster. The wall space depends on its unfolded dimensions. A 4000 × 3000 image at four bytes per pixel needs roughly 48 MB for one decoded buffer before alignment and extra render surfaces. A 100-point square at 3× scale needs about 300 pixels per side.

**How do I load a thumbnail without decoding the full original first?** Request a suitable server variant when possible. Otherwise download to a file and ask Image I/O for a thumbnail. Run synchronous decoding away from the main actor. This helper reads the first image and applies orientation metadata.

```swift
import Foundation
import ImageIO

func thumbnail(at file: URL, longestSide: Int) -> CGImage? {
    guard longestSide > 0,
          let source = CGImageSourceCreateWithURL(file as CFURL, nil) else {
        return nil
    }
    let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceShouldCacheImmediately: true,
        kCGImageSourceThumbnailMaxPixelSize: longestSide
    ]
    return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
}
assert(thumbnail(at: URL(fileURLWithPath: "/missing-menu-image"), longestSide: 0) == nil)
```

**What breaks for aspect fill?** A very wide photo scaled to a longest side of 300 may have too few vertical pixels for a square crop. Compute the required scale from both dimensions or ask the service for a crop. A positive size check alone puts no upper bound on memory.

**How should the list own images?** Keep a reusable cell lightweight. Configure a placeholder every time, cancel its obsolete interest, and associate the request with the current configuration. Downsample on a bounded worker queue. Commit the finished image on the main actor only if the token still matches. Prefetch near the visible range. Loading lazily saves work for unseen rows but can move a stall to the first scroll.

## Decide what can disappear

**Why use NSCache instead of a dictionary?** A cache can evict reconstructible objects under pressure. Accessing an entry is thread-safe, but a separate lookup followed by a load and insertion can race. Two misses may start two downloads.

```swift
import Foundation

let previews = NSCache<NSString, NSData>()
previews.totalCostLimit = 2 * 1024 * 1024
let key: NSString = "restaurant-8/photo-3/revision-2/300px"
let bytes = NSData(bytes: [UInt8](repeating: 1, count: 16), length: 16)
previews.setObject(bytes, forKey: key, cost: bytes.length)
previews.removeAllObjects()
assert(previews.object(forKey: key) == nil)
```

This toy cache stores encoded bytes. For a decoded bitmap, estimate cost with bytes per row times height. Cost limits are advisory. Include image identity, revision, requested dimensions and transformations in the key. Isolate private data by account.

**How do you prevent a rush of duplicate requests?** Have one owner register an in-flight operation per key before suspending. Let interested cells join it. Releasing one cell should not cancel another cell's only transfer. Use HTTP validators where the server supports them and avoid reloading the entire list after every image completion.

**What do you discard during a memory warning?** Drop offscreen previews, trim speculative work and release rebuildable buffers. Preserve unsaved edits. Avoid touching every faulted record just to decide what to discard. Design a steady budget first because the process can terminate before a useful warning arrives.

## Keep a database page small

**How can 100 fetched rows trigger hundreds of queries?** A Core Data fault represents an object whose property values may still need materializing. Reading a relationship in each row can cause repeated fetches. A fault can also resolve from in-memory store caches, so count actual fetches before diagnosing disk traffic.

**Would you eagerly load everything?** Prefetch a small relationship used by every visible row, fetch in batches and project only fields the list needs. Avoid prefetching every full-resolution attachment. Compare query count, memory and time to first visible row on the same data.

**Why do imported objects survive after a batch ends?** A context tracks changes, and pending edits, undo history or outside owners can retain objects. Use a dedicated context on its queue. Save or roll back deliberately, then reset only when no caller will keep using its managed objects. Pass permanent object IDs across contexts and resolve them in the destination context. Resetting a shared editing context to save memory can destroy someone's draft.

## Follow the slow frame

**What if memory is stable but scrolling still stutters?** Use Time Profiler to sample stacks during a marked scroll. Filter to the main thread and compare time in a function itself with time in its callees. Check repeated text measurement, synchronous I/O and decoding. A quiet CPU during a visible delay can mean the main thread is waiting. Inspect thread states and the frame timeline before optimizing a hot worker.

**Does an async function fix it?** A synchronous load holds its caller until completion. An asynchronous API can let the caller continue or suspend, yet expensive synchronous work after an await can still occupy the main actor. Move that work to an appropriate executor and measure again.

**What should happen at launch?** Separate cold startup from returning to a warm scene. Measure time to the first usable screen and the first interaction. Remove unnecessary startup dependencies and defer optional services. Check whether the first tap simply inherited the delay.

**How would you reduce binary size?** Inspect a release archive and the thinned download and install estimates. Attribute growth to executable code, embedded frameworks or resources. Remove unused dependencies, check release dead-code stripping and trim duplicate assets. Keep matching debug symbols for crash analysis. A smaller download alone cannot establish lower runtime memory use.

## Interview drill

Draw a graph for a menu retained by a coordinator, a loader and a callback. Remove one edge at a time. Name the measurement that would distinguish a fixed cycle from a cache warming up.

Read Apple's guides to [memory investigation](https://developer.apple.com/documentation/xcode/gathering-information-about-memory-use), [NSCache](https://developer.apple.com/documentation/foundation/nscache), [thumbnail creation](https://developer.apple.com/documentation/imageio/cgimagesourcecreatethumbnailatindex(_:_:_:)) and [managed object contexts](https://developer.apple.com/documentation/coredata/nsmanagedobjectcontext).

---

**Check yourself** — A menu survives dismissal. Which reference would you inspect first, and how would you prove the fix?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Swift fundamentals](swift.md) · [Next · Concurrency](concurrency.md)
