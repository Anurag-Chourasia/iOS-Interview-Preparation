# One percent of customers is still a lot of people

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#large-scale-systems)

A new recommendation panel raises clicks, slows launch and increases support tickets. The team wants to ship it worldwide. **What result would make you stop?** Define the decision rule before looking at the experiment.

## Scale the right resource

**What changes at a million users?** Each device still has one user interacting with it. The service sees aggregate demand, concentrated by time zone and release schedule. Estimate active users, requests per session, payload size and peak concurrency. Model a cold cache after rollout and a retry surge during recovery. Bound speculative work, stagger refreshes and support old clients.

**Which performance measurements matter?** Compare startup to usable content, scroll hitches, memory terminations, energy and request latency across device classes and network conditions. A faster median can hide a severe regression on older phones. Inspect thinned install sizes and optional media downloads separately. See [performance](performance.md).

**Would obfuscation help?** It can increase the effort of inspecting code while making diagnosis harder. Preserve the symbol and mapping artifacts needed for authorized debugging. Never depend on obfuscation to protect privileged secrets or business rules. Measure size and startup changes before adopting it.

## Roll out without losing control

**What belongs in remote configuration?** A versioned schema of bounded, known settings. Package safe defaults, validate remote values and fall back predictably when settings are unavailable. Give flags an owner, expiry and deletion plan. A stale enablement flag must not grant access to a restricted operation.

**What is a canary?** Expose a new version or behavior to a small, observable population before expanding. A staged binary rollout controls who gets an update. A feature flag can change behavior on compatible installations. A downloaded flag cannot help a crash that happens before configuration loads.

```swift
struct Rollout {
    let minimumSchema: Int
    let percent: Int
    let disabled: Bool
    func eligible(schema: Int, bucket: Int) -> Bool {
        guard !disabled, schema >= minimumSchema,
              (0...100).contains(percent), (0..<100).contains(bucket) else { return false }
        return bucket < percent
    }
}
let pilot = Rollout(minimumSchema: 3, percent: 5, disabled: false)
assert(pilot.eligible(schema: 3, bucket: 4))
assert(!pilot.eligible(schema: 3, bucket: 5))
assert(!pilot.eligible(schema: 2, bucket: 0))
```

**Why accept a bucket as input?** The assignment service supplies a stable, appropriately scoped allocation. Drawing a fresh number on every launch moves people between groups. Swift's ordinary hashValue is unsuitable for a durable cross-launch assignment. Check distributions, minimum cohort size and guardrails at each expansion. Pause on harm and verify that the fallback works offline.

**What can dynamic content change?** A client can render supported content blocks and validated media. Define allowed actions and size limits, ignore unknown blocks safely and retain a known-good view. Treat downloaded text as data. Keep executable behavior within reviewed platform and distribution constraints.

## Design an experiment you can interpret

**A/B test or rollout?** A rollout limits exposure. An experiment estimates the effect of a change. Choose an assignment unit, a control, a primary outcome, a duration and guardrails. Record assignment separately from actual exposure. Check whether allocation ratios and missing telemetry differ between groups. Avoid repeatedly stopping the moment a result looks favorable.

**What does engagement mean?** Choose an action that represents value, such as a successfully completed pickup per eligible customer. Track repeat use over a defined window, order failures and support contacts. Panel clicks can rise because a label became misleading.

**Segment or cohort?** A segment groups customers by a characteristic such as device class. A cohort shares an event or time window, such as first purchase week. Compare customers at the same age since first purchase. Specify denominator, time zone and how incomplete observation windows are handled.

```swift
struct Session {
    let id: Int
    let crashed: Bool
}
func crashFreeFraction(_ sessions: [Session]) -> Double? {
    let all = Set(sessions.map { $0.id })
    guard !all.isEmpty else { return nil }
    let affected = Set(sessions.filter { $0.crashed }.map { $0.id })
    return Double(all.count - affected.count) / Double(all.count)
}
let data = [Session(id: 1, crashed: true), Session(id: 1, crashed: true),
            Session(id: 2, crashed: false)]
assert(crashFreeFraction(data) == 0.5)
assert(crashFreeFraction([]) == nil)
```

**Why count sessions rather than reports?** Duplicate crash reports should not count one session twice. The example assumes a complete session inventory. A crash-only feed lacks a denominator. Define session boundaries, delayed uploads and what kinds of termination count. Crash-free users answer a different question.

## Make recommendations optional

**How do you personalize a home screen?** Begin with a useful default such as available items at nearby stores when the customer supplied a location. Retrieve eligible candidates, filter unavailable products and rank the rest. Offer a generic fallback for a cold start, missing permission or model failure.

**Should inference run on the device?** Compare latency, offline behavior, model download size, battery and data exposure. A local model may use less network data but still emit sensitive analytics. Version features and models together, monitor drift and retain the previous compatible path.

**What changes for generated suggestions?** Separate suggestions from trusted catalog facts. Validate IDs and availability, show uncertainty and require explicit confirmation before a consequential action. Evaluate incorrect and harmful results across languages. Provide a way to report problems and disable the feature.

## Account for every copy of data

**How do you instrument analytics?** Maintain an event dictionary with purpose, approved fields, owner, schema version and expiry. Use bounded queues, deduplicate retries and inspect actual outbound payloads from third-party SDKs. Avoid raw searches, payment details and persistent identifiers without an established need and authority.

**Is one consent toggle enough?** Map each processing purpose and applicable rules with privacy specialists. Under the [GDPR](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng), establish a lawful basis, apply minimization and storage limitation, and support applicable rights. Consent is one possible basis. When relying on it, record the choice and offer withdrawal. Review [California's CCPA guidance](https://oag.ca.gov/privacy/ccpa) for covered businesses, including applicable access, correction, deletion, sale or sharing opt-out and sensitive-information rights. Jurisdiction and exceptions matter. Apple's [tracking and privacy requirements](https://developer.apple.com/app-store/user-privacy-and-data-use/) are an additional platform consideration.

**What happens after withdrawal?** Recheck permission before collection and transmission, update downstream settings and handle queued data under the approved policy. A disabled UI toggle cannot stop an SDK already collecting in the background unless the integration actually changes its behavior.

**How do I implement deletion?** Verify the requester, map data across primary stores, devices, analytics, vendors and backups, and track completion with retries. Define retention by category and a reason for any applicable legal hold. GDPR erasure rights have exceptions. Prevent an old backup or offline device from silently restoring deleted records. Test the restore path and retain only appropriate evidence of fulfillment.

## Align platforms without copying screens

**What must match between iOS and Android?** Share eligibility, event semantics, monetary units, error recovery and accessibility outcomes. Let navigation and controls follow platform conventions. Run common fixtures for duplicate events, missing data and older app versions. Feature parity may need a fallback when a platform lacks a capability.

**Principal round** — A pilot improves checkout completion by one percentage point overall but makes the slowest devices unusable. Break out the affected cohort, validate sample size and investigate selection effects. Pause expansion there, measure a lightweight fallback and set a deadline for the next decision. Report both customer impact and the cost of maintaining divergent paths.

---

**Check yourself** — A rollout improves completion overall while older phones regress. What would make you pause it?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Fintech](fintech.md) · [Next · Behavioral interview](behavioral.md)
