# Networking an order screen

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#networking)

The customer sees “Preparing” after a restaurant marks an order ready. Which part of the journey can you prove worked? Start with the bytes, then the meaning of those bytes, then whether the screen should accept them.

## Did the request succeed?

**The data task finished without throwing. Can I show the order?** A courier delivered an envelope. It could contain a receipt, a refusal or somebody else's receipt. Check the HTTP response, decode the expected body and verify the identity before accepting it.

For this endpoint the contract is a 200 response with one complete snapshot. Run this Swift example on its own with Foundation. The assertions use local data.

```swift
import Foundation

struct Snapshot: Decodable {
    let id: Int
    let revision: Int
    let status: String
}

enum LoadError: Error {
    case notHTTP, status(Int), wrongOrder, invalidRevision
}

func parse(_ data: Data, status: Int, expectedID: Int) throws -> Snapshot {
    guard status == 200 else { throw LoadError.status(status) }
    let value = try JSONDecoder().decode(Snapshot.self, from: data)
    guard value.id == expectedID else { throw LoadError.wrongOrder }
    guard value.revision >= 0 else { throw LoadError.invalidRevision }
    return value
}

func load(_ request: URLRequest, id: Int, session: URLSession) async throws -> Snapshot {
    let (bytes, response) = try await session.data(for: request)
    guard let http = response as? HTTPURLResponse else { throw LoadError.notHTTP }
    return try parse(bytes, status: http.statusCode, expectedID: id)
}

let body = Data(#"{"id":42,"revision":9,"status":"ready"}"#.utf8)
let order = try parse(body, status: 200, expectedID: 42)
assert(order.revision == 9)
do {
    _ = try parse(Data(), status: 503, expectedID: 42)
    assertionFailure("Expected a service error")
} catch LoadError.status(503) {}
do {
    _ = try parse(body, status: 200, expectedID: 51)
    assertionFailure("Wrong order accepted")
} catch LoadError.wrongOrder {}
```

**Why check the status first?** A gateway might return an HTML error page. Decoding it first turns an outage into a misleading JSON bug. Keep transport failures, HTTP failures, decoding errors and invalid domain values distinguishable.

**Would every endpoint use that guard?** A successful delete may return 204 with no body. A 202 may acknowledge a job that still has to run. A 304 during revalidation requires a stored representation. Specify acceptable responses per operation.

**What if the server sends a new status?** A string decodes successfully even when the UI has no matching state. Decide how to display an unknown value. A closed enum with synthesized decoding can reject the entire record. Use `Decodable` for reading, `Encodable` for writing and `Codable` for both. When debugging a `DecodingError`, record the category and a sanitized coding path. Keep customer payloads out of logs.

## Who owns the request?

**What does URLSession actually do?** A session manages transfers using shared policies. A URLRequest describes one operation. A task represents work in progress. A delegate can handle challenges, redirects and progress. Configure the session before creating it, then reuse it for requests with compatible policies.

| Need | Starting point | Where it breaks |
|---|---|---|
| Small JSON response | Data task or `data(for:)` | A huge response consumes memory before decoding |
| Send a receipt image | Upload task from a file | A server expecting multipart form data cannot interpret a bare image as a form |
| Save a long video | Download task | A temporary file URL is unsuitable as a permanent library entry |
| Receive live changes | WebSocket task | A dropped connection can leave a gap in the feed |

**How would you make a multipart upload?** Agree on the field names and accepted media types. Put the same boundary token in the Content-Type header and the body delimiters. Give each part its disposition, field name and any file metadata, separate headers from bytes with a blank line and close the last boundary. Use CRLF line endings. Write a large body incrementally to a file and upload the file.

**What if the app leaves the foreground?** For a long transfer, configure a background session with a stable identifier and a delegate. Reconnect to that session on relaunch, associate tasks with persistent records and move downloaded files to durable storage before the download callback returns. Check space, HTTP status and expected file integrity. Resume data may be unavailable or rejected, so plan a restart. A foreground data task does not gain these properties just because you created it inside a Task.

**Does async mean background?** Awaiting lets a Swift task suspend. Synchronous parsing still occupies the executor that runs it. Avoid blocking the main actor with a semaphore or expensive decoding. With Combine, start from `dataTaskPublisher(for:)`, validate status in `tryMap`, decode, then switch delivery to the main queue for UI work. Retain the cancellable for the intended lifetime.

## Which response belongs on screen?

**I cancelled the old task. Why did stale data still win?** A result may already be queued. Cancel obsolete work and check again when committing state. A request generation answers “Is this still the same screen selection?” A revision answers “Is this data older than the snapshot I have?”

```swift
struct Selection {
    var generation = 0
    var latest: Int?

    mutating func select() {
        generation += 1
        latest = nil
    }

    mutating func accept(_ revision: Int, for request: Int) -> Bool {
        guard request == generation, revision >= 0 else { return false }
        if let latest, revision <= latest { return false }
        latest = revision
        return true
    }
}

var view = Selection()
view.select()
let firstVisit = view.generation
view.select()
let secondVisit = view.generation
let fresh = view.accept(9, for: secondVisit)
let delayed = view.accept(8, for: secondVisit)
let wrongVisit = view.accept(10, for: firstVisit)
assert(fresh && !delayed && !wrongVisit && view.latest == 9)
```

**Where does this model break?** It assumes one serialized owner and full snapshots. Persist the latest revision per account and order across visits if you need monotonic reads after reopening. A partial update numbered 9 may require missing update 8. Fetch a full snapshot on gaps. Treat contradictory payloads for the same revision as a service inconsistency.

**What belongs in URLCache?** Let HTTP cache policy and validators such as ETags govern reusable responses. For an offline feature, persist domain records with account ownership, a timestamp and an explicit freshness policy. Display the last known state with its age. Isolate accounts and clear private state on sign-out. A cache entry can be evicted at any time.

## When is retry dangerous?

**A checkout timed out. Should I send it again?** The restaurant may have accepted the order just before the connection dropped. A timeout establishes uncertainty. For a create operation, agree on a stable idempotency key, its lifetime, its payload rules and a lookup path with the backend. Keep the key across retries of the same user intent. Generate a new one for a genuinely new order.

**What about a read?** Retry transient failures within a total deadline. Respect server retry instructions, cap the number of attempts and stop on cancellation. With exponential backoff, grow the delay ceiling after each failure and choose a random delay within it. If every phone retries at exactly the same instant, the recovery traffic can cause a second outage.

**How do you test the budget?** Use a fake clock. Suppose you have six seconds left and the server asks you to wait ten. End this attempt and surface a retry state. A request inactivity timeout can restart as bytes arrive. Set a resource timeout and an overall user-facing deadline when the operation includes multiple requests.

**Can reachability prevent errors?** A path monitor can inform an offline banner. It cannot prove a particular server will respond. Try the request and handle the result. Use `waitsForConnectivity` for appropriate foreground work that can wait.

## What crosses the trust boundary?

**Where should authentication live?** Apply credentials in a request builder scoped to approved HTTPS origins. A wrapper can add tracing, coordinate one token refresh for concurrent failures and limit each request to one eligible replay. A 403 can mean the signed-in user lacks permission. Refreshing repeatedly will not grant it.

**The server redirects an upload. Should the client follow?** Check destination origin, method and body replay policy. Reject unexpected targets and avoid forwarding secrets across origins. For default or ephemeral sessions use the task delegate's redirect callback. Background sessions follow redirects automatically, so avoid relying on that callback to enforce policy there.

**Does HTTPS solve everything?** HTTP defines message semantics. HTTPS adds TLS protection in transit and server authentication under the trust policy. It cannot decide which customer may read order 42. The service must authorize that access.

**Would you pin a certificate?** Start with platform trust evaluation. When a documented requirement calls for narrower trust, configure domain-specific public key pins through App Transport Security, test intended and unexpected chains, stage replacement keys and rehearse rotation. Shipping a single pin without a recovery plan can lock every installed client out during a certificate change. See [Apple’s identity pinning guidance](https://developer.apple.com/news/?id=g9ejcf8y).

## How should the API evolve?

**REST or GraphQL?** For a single order, a resource endpoint with a stable identifier, validator and predictable errors is straightforward. A dashboard combining several related resources may benefit from client-selected GraphQL fields. Account for query cost, field-level errors and caching. Measure the actual number of round trips and bytes before switching.

**Why did pagination skip an order?** Insert a new item at the top between two offset-based reads. Page boundaries move. Prefer an opaque cursor over a stable sort with an ID tie-breaker. Track the cursor per query, deduplicate by ID and stop when there is no next cursor. Ask whether the service offers snapshot consistency when records change during paging.

**How live must tracking be?** Poll only while freshness matters. A push can prompt a refresh but may arrive late or never arrive. For an active tracking screen, a WebSocket can reduce update latency. Connect, resume the task, receive repeatedly, and reconcile from the last known revision after reconnecting. Bound retries and stop when the feature closes.

**Staff follow-up** — How would you cut bandwidth without hiding stale orders? Compare bytes per active order and age of the last confirmed status. Try conditional reads, smaller images, selective fields and coalesced refreshes. Segment results by network quality and client version. Roll back if stale displays increase even when transfer costs fall.

### References and practice

Review [URLSession](https://developer.apple.com/documentation/foundation/urlsession), [background downloads](https://developer.apple.com/documentation/foundation/downloading-files-in-the-background) and [HTTP idempotence](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.2). Then run the [order tracking interview](order-tracking-interview.md).

---

**Check yourself** — A payment times out after submission. Which fact is missing before retrying?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Architecture and SOLID](architecture.md) · [Next · Persistence](persistence.md)
