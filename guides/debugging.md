# Debug a checkout that fails once in fifty attempts

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#debugging)

A customer taps Retry on a slow connection. The price disappears, the app freezes and sometimes exits. Start a timeline. A missing label, a hang and a crash can have different causes even when reported as one bug.

## Stop on the interesting event

**Where would you put the first breakpoint?** Stop where the price is committed to view state. Condition it on the affected order and a missing price. A breakpoint on every network callback can change timing enough to hide the problem. Add a breakpoint action with automatic continuation when you need a sequence of observations.

**What is LLDB doing?** Xcode's debugger can pause threads, inspect frames and evaluate expressions. Begin with the current frame and stack. The following commands assume a local variable named order.

```text
(lldb) thread backtrace
(lldb) frame variable order
(lldb) p order.id
(lldb) po order
```

**Why did po return less information than p?** The common p command prints an expression result. The po form asks for an object-style description. A custom description can omit fields, perform work or expose private information. Prefer frame variable for direct inspection when possible. Optimized builds may have eliminated locals. Avoid debugger expressions that mutate the failing state.

**Should I install extra commands?** [Chisel](https://github.com/facebook/chisel) is a third-party collection of LLDB commands for tasks such as inspecting view hierarchies. Understand the built-in workflow first. Check compatibility and provenance before loading scripts. A reproduction should remain understandable on a teammate's clean setup.

## Follow the missing view

**Is the label empty or hidden?** Pause at the failure and capture the view hierarchy in Xcode. The hierarchy is a tree of parent and child views. Check the label's text, bounds, alpha and hidden state, then inspect ancestors for clipping, transforms and overlapping siblings. Compare coordinates in a shared coordinate space.

**What does an Auto Layout warning tell you?** Required relationships cannot all hold, so the engine may break one to continue. Set a symbolic breakpoint on UIViewAlertForUnsatisfiableConstraints. Give constraints identifiers so the printed list points back to your code. An ambiguous layout can also admit several solutions without the same warning.

```swift
let container = 280
let horizontalMargins = 32
let requiredTitle = 200
let gap = 12
let requiredPrice = 72
let shortage = requiredTitle + gap + requiredPrice + horizontalMargins - container
assert(shortage == 36)
```

**Which constraint should lose?** First check for accidental duplicate constraints and unwanted autoresizing mask conversion. If the numbers really cannot fit, change the design. Let the title wrap or stack the price vertically. Reducing an arbitrary priority can make the warning vanish while hiding the total. Repeat in the original locale and text size.

## Explain the slowdown

**Why does the fifth retry take longer?** Capture a Memory Graph after closing the screen. Find surviving controllers and inspect incoming strong references. A closure retained by a subscription may point back to its owner. Confirm what should still be alive. Remove the suspected edge, repeat and compare counts. See [memory investigation](memory.md#separate-a-leak-from-a-peak).

**How do I simulate a weak connection?** Network Link Conditioner or available device network profiles can introduce delay, constrained bandwidth and loss. Record the settings and restore them afterward. For a repeatable automated test, use a controlled transport to return an old success after a new failure. Random network loss alone cannot guarantee that ordering.

**Which instrument should I reach for?** Record only the failing interaction. Use Time Profiler for CPU stacks, Allocations for object growth and thread-state or hang analysis for waits. A Core Animation or animation hitches trace connects a late frame to rendering work. For GPU-heavy drawing use supported GPU counters, Metal System Trace or a frame capture on a representative device. Compare texture uploads, overdraw and offscreen work against the hitch. A CPU bottleneck can leave the GPU idle.

## Keep evidence without keeping customer data

**What is the difference between a print and structured logging?** Console output is a way to observe events. Apple's unified logging system lets you group events by subsystem and category, select severity and mark interpolated data for privacy. A small domain-specific wrapper can keep the event vocabulary consistent.

```swift
import OSLog

enum SaveEvent: String {
    case queued, acknowledged, retryScheduled
}
func record(_ event: SaveEvent, attempt: Int) {
    let log = Logger(subsystem: "example.checkout", category: "save")
    log.info("Event \(event.rawValue, privacy: .public), attempt \(attempt, privacy: .public)")
}
record(.retryScheduled, attempt: 2)
```

**Why these fields?** They are controlled example values. Never mark arbitrary server errors, tokens or customer notes public. Use debug for temporary detail, info for useful context, notice for important transitions, error for failed operations and fault for severe invariant failures. Storage and visibility depend on system policy. A missing log line alone proves little.

## Turn a crash into a regression test

**What is in a crash report?** Look for app build and architecture, OS, termination reason, exception information, thread stacks and loaded binary images. Distinguish an exception, a watchdog termination and memory pressure. A memory termination may have a different diagnostic report and no useful crashing thread.

**Why are the frames just addresses?** Symbolication matches addresses against symbols from the exact binary. Keep the archive and dSYMs for every distributed build and relevant framework. Match UUID and architecture from the report. Rebuilding the same source later does not guarantee matching symbols.

```text
dwarfdump --uuid Sample.app/Sample
dwarfdump --uuid Sample.app.dSYM/Contents/Resources/DWARF/Sample
```

**How would you add crash reporting?** Decide what telemetry is permitted, configure collection appropriately and test a controlled failure in a dedicated test build. [Firebase Crashlytics](https://firebase.google.com/docs/crashlytics/ios/get-started) can group reports and associate them with versions. Verify symbol upload and collection settings. Never attach raw checkout forms or network bodies.

**What goes into the issue?** Include the first affected build, an anonymized device and OS breakdown, reproduction conditions, the symbolicated application frame, event sequence and impact with a denominator. Reproduce with synthetic data, add a regression test and compare the fixed cohort with a comparable baseline. A falling crash count during falling traffic is inconclusive.

Read [Apple's symbolication guide](https://developer.apple.com/documentation/xcode/adding-identifiable-symbol-names-to-a-crash-report) and [Logger reference](https://developer.apple.com/documentation/os/logger).

---

**Check yourself** — A production crash has only addresses. How do you decide whether an archive contains matching symbols?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Testing](testing.md) · [Next · Performance](performance.md)
