# Which iOS framework owns this feature?

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#platform-features)

A restaurant wants a pickup widget, a QR code at the counter, a voice shortcut, a route preview and a camera that recognizes receipts. Before naming an API, ask **where does the experience run, what data does it need and what happens if permission is denied?**

## Share a small snapshot

**Can a widget read the app's singleton?** An app extension runs in a host-managed context with its own lifecycle and constraints. A singleton belongs to one process. Think of a noticeboard outside a shop. It needs a published copy of the opening hours, and the shop can be closed when someone reads it.

**What is an App Group?** An entitlement allows designated targets to access shared resources. Configure the group on each participating target. Use a shared defaults suite for simple preferences or the shared container URL for a file. Version the payload, write atomically and decide which process owns updates. A common directory does not serialize writers.

```swift
import Foundation

struct Board: Codable {
    let schema: Int
    let account: String
    let expires: Date
    let status: String
}
func visible(_ data: Data, account: String, now: Date) -> String? {
    guard let card = try? JSONDecoder().decode(Board.self, from: data),
          card.schema == 1, card.account == account, now < card.expires else { return nil }
    return card.status
}
let cutoff = Date(timeIntervalSince1970: 100)
let bytes = try JSONEncoder().encode(Board(schema: 1, account: "sample",
                                           expires: cutoff, status: "Ready"))
assert(visible(bytes, account: "sample", now: cutoff.addingTimeInterval(-1)) == "Ready")
assert(visible(bytes, account: "sample", now: cutoff) == nil)
assert(visible(bytes, account: "other", now: cutoff.addingTimeInterval(-1)) == nil)
```

**Would you include the door code?** A snapshot may be visible outside the app. Share only safe display data. Remove it on sign-out and request a refresh. Do not rely on an immediate redraw for security.

**How do extensions differ?** A Share extension accepts declared content from another host through the extension context. Inspect item providers, validate type and size, copy needed data into owned storage and complete or cancel the request. A Photos editing extension conforms to PHContentEditingController, consumes the supplied editing input, renders to the designated output and records adjustment data for compatible re-editing. Handle cancellation and unsupported previous edits. Neither extension should assume unlimited memory or time.

## Schedule a widget

**How would you implement a Today widget today?** Clarify whether the interviewer means an older Today extension or a modern widget. For a new Home Screen experience, add a WidgetKit extension. Give the widget a stable kind, configuration, SwiftUI content and a provider. Use a placeholder for a quick representation, a snapshot for previews and dated timeline entries for real content.

**What does the timeline predict?** A booking time is known. The moment a kitchen actually finishes cooking is unknown. Schedule entries for predictable changes. When new data arrives, update shared state and request an appropriate reload. The system controls refresh scheduling. A requested date is no promise of an exact network wakeup.

| Family | What fits | What to avoid |
|---|---|---|
| Small system widget | Current status and next time | A crowded list of every event |
| Medium or large | Status plus a few upcoming items | Exposing private instructions |
| Accessory families on supported surfaces | A compact indicator or short text | Assuming every family exists on every platform |

**How do you test it?** Render each supported family with fresh, stale, redacted, loading and signed-out data. Move the clock across the pickup deadline. Ensure a tap routes to an authorized screen even after the account changes. Read [WidgetKit](https://developer.apple.com/documentation/widgetkit).

## Enter through several doors

**What should happen when someone scans a code outside the restaurant?** An App Clip can provide a focused task without requiring the full installation. Configure the App Clip target, invocation experience and associated URL. Parse the branch identifier, resolve it with the service and offer a fallback path when the experience is unavailable. Keep sensitive details out of the invocation URL.

**Universal link or deep link?** Deep linking describes opening a specific destination. A universal link uses an HTTPS URL associated with an app through the website's apple-app-site-association file and the app's Associated Domains entitlement. Configure matching paths, support the website fallback and route cold and warm launches through the same validator.

**How is Handoff different?** It continues an activity across devices. Publish an NSUserActivity with a supported activity type and a minimal reference to the current task. Handle continuation by restoring the destination after checking the active account and current state. A reference to a private order does not confer access.

**Can Siri place the same order again?** SiriKit provides established intent domains and extension-based integrations. App Intents lets an app expose supported actions, parameters and entities to system experiences such as Shortcuts. Define a clear title, typed parameters and a perform method that calls shared application logic. Resolve ambiguity and require suitable authentication and confirmation for sensitive actions. Retrying an intent must not silently create a second purchase.

For practice, route a link, widget tap and voice intent to one pending-order lookup. Reject deleted or unauthorized records consistently. Review [App Clips](https://developer.apple.com/documentation/appclip), [universal links](https://developer.apple.com/documentation/xcode/supporting-universal-links-in-your-app), [NSUserActivity](https://developer.apple.com/documentation/foundation/nsuseractivity) and [App Intents](https://developer.apple.com/documentation/appintents).

## Place an object or plot a route

**Should I use ARKit or RealityKit?** For a tabletop menu preview, ARKit tracks the device relative to the world and supplies observations such as planes and anchors. RealityKit can display and simulate entities in that scene. Ask for camera access, check support, choose a tracking configuration and use a raycast to find a placement. Attach an appropriately scaled entity to an anchor.

**What happens when tracking degrades?** A dim or featureless surface can make placement unreliable. Communicate tracking state, pause placement when needed, handle interruption and offer a regular image. A visually stable model can still have the wrong physical scale, so compare it with a known dimension.

**How does a pickup map differ?** MapKit displays geographic coordinates, annotations and overlays. Use a stored restaurant coordinate when you only need to show the branch. Request location access in context if the customer asks for a route from their current position. Handle unavailable routes and imprecise location. Direction estimates change with transport mode and time.

```swift
import CoreLocation

let shop = CLLocationCoordinate2D(latitude: 17.4, longitude: 78.5)
let invalid = CLLocationCoordinate2D(latitude: 105, longitude: 78.5)
assert(CLLocationCoordinate2DIsValid(shop))
assert(!CLLocationCoordinate2DIsValid(invalid))
```

**Can valid coordinates still be wrong?** Swapping 17.4 and 78.5 produces another valid pair far away. Validate the service's coordinate order and compare against the selected branch. See [ARKit](https://developer.apple.com/documentation/arkit), [RealityKit](https://developer.apple.com/documentation/realitykit) and [MapKit](https://developer.apple.com/documentation/mapkit).

## Read a receipt with a model

**Do I need to train a model to read text?** Start with a Vision text recognition request. Supply the correct image orientation and relevant language hints, process off the main actor and convert recognized regions into display coordinates. A receipt total may appear next to a subtotal or tax. Keep the original crop available for review before accepting a value.

**Where do Create ML and Core ML fit?** Create ML can train a model for supported tasks from labeled examples. Core ML runs compatible models on Apple devices. Add the model to the target, inspect generated input and output types, reproduce training preprocessing and run representative inference. Vision can handle image preparation and a Core ML request for an appropriate vision model.

**How do you choose a threshold?** Use held-out examples from different receipts and devices. Group images of the same receipt together when splitting data. Decide whether a mistaken amount or an extra manual review costs more. A raw score does not by itself establish a probability of correctness.

```swift
enum Decision: Equatable { case suggest, review }
func classify(score: Double, required: Double, matchesTotal: Bool) -> Decision {
    guard (0...1).contains(score), (0...1).contains(required),
          score >= required, matchesTotal else { return .review }
    return .suggest
}
assert(classify(score: 0.99, required: 0.8, matchesTotal: false) == .review)
assert(classify(score: 0.8, required: 0.8, matchesTotal: true) == .suggest)
assert(classify(score: .nan, required: 0.8, matchesTotal: true) == .review)
```

The cutoff is a fictional exercise. A suggestion still needs confirmation before changing a financial record.

**What about spoken instructions?** Speech recognition turns authorized audio into text. Request speech and microphone access as applicable, handle recognition availability and distinguish partial hypotheses from final results. Stop audio capture and finish or cancel the recognition task when the interaction ends. Offer typing when access is denied. Verify on-device support before promising local-only processing.

**Can Natural Language replace speech recognition?** It processes text, for example by identifying language, tokenizing or tagging. A short multilingual address may give ambiguous results. Preserve user input and ask for confirmation when interpretation matters.

Read [Vision](https://developer.apple.com/documentation/vision), [Core ML](https://developer.apple.com/documentation/coreml), [Create ML](https://developer.apple.com/documentation/createml), [Speech](https://developer.apple.com/documentation/speech) and [Natural Language](https://developer.apple.com/documentation/naturallanguage).

## Capture and render

**How do you record a short video?** AVFoundation connects capture inputs and outputs in an AVCaptureSession. Request camera access and audio access if recording sound. Choose supported devices, configure inputs and an AVCaptureMovieFileOutput on a serialized session execution context, and start the session away from the main thread. Keep preview presentation on the UI side. Record to a unique URL, stop and inspect the final recording callback before exposing the file. Handle device interruptions and insufficient space.

**Why didn't my filter produce a file?** Core Image describes image operations lazily. A CIImage can represent a recipe. A CIContext renders it. Apply the filter, preserve the intended extent and render to a destination. Reuse contexts during repeated work.

```swift
import CoreImage

let area = CGRect(x: 0, y: 0, width: 40, height: 30)
let source = CIImage(color: .red).cropped(to: area)
let result = source.applyingFilter("CIPhotoEffectMono")
let context = CIContext()
let rendered = context.createCGImage(result, from: area)
assert(rendered?.width == 40 && rendered?.height == 30)
```

**What would you verify beyond dimensions?** Check orientation, color management, the appearance of edges and memory use on full-size photos. Filters such as blur can change the extent. A still-image helper cannot stand in for a complete Photos extension or a live video pipeline.

See [AVFoundation](https://developer.apple.com/documentation/avfoundation), [Core Image](https://developer.apple.com/documentation/coreimage) and [the Photos editing contract](https://developer.apple.com/documentation/photosui/phcontenteditingcontroller).

---

**Check yourself** — A widget still shows the previous account. Where should sensitive display data have been excluded?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Notifications](notifications.md) · [Next · RxSwift](rxswift.md)
