# System design through six changing constraints

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#system-design)

An interviewer asks you to design a social feed. Ten minutes later it has to work offline. Then the app must support live video. A list of frameworks will not explain which guarantees survive those changes.

## Draw the first read and write

**Where should I start?** Ask who uses the feature, which action matters most, how stale data may be and what must survive interruption. Estimate the load on one device separately from service traffic. Draw one read and one write before adding modules.

```mermaid
flowchart LR
    Screen --> Model[Presentation state]
    Model --> Store[Repository]
    Store --> DB[Local records and outbox]
    Sync[Sync worker] --> DB
    Sync --> API[Authorized service]
    Events[Remote change hints] --> Sync
```

The screen observes local records. A write persists the edit and a pending operation together. A worker exchanges changes with the service and updates the store. Remote events prompt reconciliation. An app that can fetch everything on demand may need much less infrastructure.

**When does offline-first break?** A saved draft can succeed locally. Claiming the last ticket needs an authoritative reservation. Display pending status, scope queues by account, persist operation IDs across restarts and resolve conflicts against a base revision. Treat deletion as a change. A stale device must not restore deleted records. See [the draft exercise](persistence.md#synchronize-without-losing-a-draft).

## A photo feed becomes a news reader

**What belongs on the phone?** For a photo network, keep post IDs, author references, visibility, moderation state and media variants separate from ranking. The service returns an ordered page plus an opaque cursor. The client renders saved items first, requests changes and merges by identity. For news, distinguish publication time from correction time and preserve reading position when headlines update.

**Why did a post appear twice?** New content shifted the second page or the server intentionally overlapped pages. Preserve a stable display order while applying a newer representation of an existing item.

```swift
struct Post {
    let id: Int
    let version: Int
}
struct Feed {
    private(set) var order: [Int] = []
    private(set) var posts: [Int: Post] = [:]
    mutating func append(_ page: [Post]) {
        for post in page {
            if let old = posts[post.id] {
                guard old.version < post.version else { continue }
            } else {
                order.append(post.id)
            }
            posts[post.id] = post
        }
    }
}
var feed = Feed()
feed.append([Post(id: 9, version: 1), Post(id: 4, version: 2)])
feed.append([Post(id: 4, version: 1), Post(id: 9, version: 3)])
assert(feed.order == [9, 4] && feed.posts[9]?.version == 3)
assert(feed.posts[4]?.version == 2)
```

**Where does this example stop?** It cannot reorder a refreshed ranking or revoke a private post. Handle server removals and permission changes explicitly. Key cursors by account and query. Cancel or ignore stale page requests after changing filters. Use a separate refresh path when the ranking snapshot expires.

**What about images and uploads?** Use a small decoded memory cache and bounded disk storage for reusable bytes. Include size, transformation, account and revision in cache identity. For a large upload, persist the file and upload session, track acknowledged parts if the service supports chunking and finalize idempotently. Resume from server-confirmed progress. A local progress bar reaching 100% does not prove publication.

## A message becomes a call

**How do you support chat?** Persist each outgoing message with a local ID. Reuse that ID on retry. The service assigns a conversation position and acknowledges acceptance. Keep delivered and read states distinct. Reconcile missing positions after reconnecting and deduplicate echoes of your own messages. Decide the privacy and encryption model before promising server-side search or multi-device history.

**WebSocket or push?** Use a live connection for low-latency exchanges while active. A push can alert or prompt a refresh while the app is inactive. Neither provides a durable record of every message. Keep a cursor and a catch-up endpoint. Bound retries and show whether a pending message is still unsent.

**Can we send a video call over the same chat channel?** Use signaling to negotiate participants and session state. A real-time media stack handles capture, codecs, connectivity, secure media and playback. Plan for NAT traversal and relay capacity, jitter, packet loss, changing bandwidth, audio interruptions, route changes and camera permission. Sacrifice video resolution before intelligible audio. Measure time to first audio, freezes and reconnect success. See [WebRTC peer connections](https://webrtc.org/getting-started/peer-connections).

**What changes for a recorded lecture?** [HTTP Live Streaming](https://developer.apple.com/streaming/) offers variants and media segments. Use AVPlayer and let adaptive playback respond to bandwidth and buffer conditions. A larger buffer can reduce stalls but increase startup time. Preserve playback position, refresh expiring authorization and handle a network change mid-segment. Interactive calls have much less tolerance for buffering.

## A driver app becomes a fitness tracker

**Which location is current?** A driver can go offline inside a tunnel. Store timestamp, accuracy and sequence with each sample. Mark stale displayed locations. Request only the access required for the active experience and stop collection when duty ends. A server must resolve competing job acceptances. A confident-looking map pin cannot reserve a ride.

**What should run in the background?** Use supported [Core Location](https://developer.apple.com/documentation/corelocation) capabilities for a justified use case. Adjust precision and frequency to the task. Batch uploads where latency allows. Test denied permission, reduced accuracy, a locked device and transitions between networks. Make the tracking state and stop action clear.

**Can we reuse that pipeline for a workout?** Reuse bounded buffering, timestamp checks and interruption handling. A workout needs explicit session boundaries, units, source provenance and user-controlled health access. Use [HealthKit](https://developer.apple.com/documentation/healthkit) where appropriate. Reject impossible samples, distinguish pauses from gaps and retain enough information to explain an aggregate. Smoothing can erase a real sprint. Compare estimates against labeled routes and measure battery cost.

## A product search becomes a checkout

**How do we find an item while typing?** Normalize for the intended language, debounce requests, retain the active query identity and reset its cursor when filters change. Show recent local results as saved data. Ensure a late response for “tea” cannot replace “teapot”. Provide retry and an explicit empty result.

**How do two devices share a basket?** Define line identity using product and options. Distinguish an absolute quantity from an increment. If a phone sets quantity to two while a tablet removes the line, choose and document a conflict policy. Submit the expected basket revision. Reprice inventory and discounts on the service before confirmation. Show material changes to the customer.

**Is a timeout a declined payment?** No. Keep an operation identifier and reconcile against the payment service before permitting another charge. Prefer provider tokenization, narrow credentials and verified service-side state transitions. Separate purchase authorization from final settlement. Work through the [payment exercise](fintech.md#survive-an-unknown-outcome).

## A checkout becomes a banking app

**Can a balance be optimistic?** Label pending transfers separately from posted ledger entries. Define available and posted balances with the service. Authorize account access on each operation, bind confirmation to amount and recipient, protect locally cached records and plan for account recovery and device loss.

**Should we build face recognition?** For local access use platform authentication and suitable Keychain access controls. The app receives a policy result, not a face template. Local verification cannot substitute for service-side transaction authorization. Handle changed enrollment, unavailable biometrics and required step-up authentication. See [the session design](security.md#keep-a-session-from-returning).

**What analytics actually helps?** Define one event per decision point, for example transfer submitted and status reconciled. Use stable event IDs for retry, a schema version, a bounded queue and a retention policy. Exclude account details and free text. Respect consent changes before upload. Compare completion and recovery by app version and connection class. Losing analytics must never prevent a payment from finishing.

**Principal round** — A proposal would make every feature use the banking sync engine. Name one shared guarantee worth funding, one guarantee that does not transfer and one measurable condition for stopping the migration. A video player can drop obsolete frames. A ledger cannot drop obsolete-looking transactions.

---

**Check yourself** — Which guarantee can chat, streaming and a ledger share, and which event may each safely drop?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · App Store distribution](distribution.md) · [Next · Fintech](fintech.md)
