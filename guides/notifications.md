# The order was delivered before the notification

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#notifications)

A phone reconnects and displays “Your food is ready” after the customer already collected it. The provider saw a successful response. **Which part of delivery did that response confirm?** Acceptance by the push service. It cannot establish that the phone displayed the message, the customer saw it or the order is still ready.

## Separate consent from routing

**What is APNs?** Apple Push Notification service accepts remote notifications from an authenticated provider and routes them to Apple devices. The provider knows the order event. The phone knows the user's current notification settings. Neither can guarantee immediate presentation.

1. Configure the app's push capability, signed entitlements and provider credentials. Assign a UNUserNotificationCenter delegate early enough to handle incoming actions.
2. Explain the benefit when the customer opts into tracking. Request the relevant authorization options and inspect the resulting settings. Handle denial without blocking access to order history.
3. Register with UIApplication for remote notifications. Handle both registration success and failure. Forward the current opaque device token through an authenticated channel and update the account association on the server.
4. The provider addresses the correct environment and topic. It records the service response, handles invalid registrations and retries transient delivery failures with a budget.

**Does a token mean the customer agreed to alerts?** No. Registration supplies a routing address. Notification authorization governs user-facing behavior. The token can change. Request registration at launch, handle replacements and disassociate the installation on sign-out. A device token is neither a permanent user ID nor evidence of authorization.

**What if we use Firebase Cloud Messaging?** FCM offers a provider layer with its own registration token and messaging features. Apple delivery still uses APNs. Configure APNs credentials, follow the SDK's token mapping and refresh procedure and avoid mixing token types in the backend. Review [FCM setup](https://firebase.google.com/docs/cloud-messaging/ios/client) and [APNs registration](https://developer.apple.com/documentation/usernotifications/registering-your-app-with-apns).

## Pick the right notification

**Local or remote?** A device can schedule a reminder for a known pickup time. Only the kitchen knows when cooking actually finishes. Use a remote event for that change and keep an in-app status screen for customers who decline alerts.

**What does the system manage?** UNUserNotificationCenter handles settings, authorization, categories, scheduling, pending requests and delivered notifications. A time interval trigger is relative, a calendar trigger matches date components and a location trigger depends on region conditions and appropriate access.

```swift
import UserNotifications

let content = UNMutableNotificationContent()
content.title = "Check your pickup time"
content.categoryIdentifier = "PICKUP"
content.threadIdentifier = "order-42"
let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 900, repeats: false)
let reminder = UNNotificationRequest(identifier: "order-42-reminder",
                                     content: content, trigger: trigger)
assert(reminder.content.threadIdentifier == "order-42")
assert(reminder.trigger?.repeats == false)
```

The example only builds a request. In an authorized app, add it to the notification center, handle errors and remove the pending request when the order is cancelled. Removing a pending request and removing an already delivered notification are separate operations.

**How do alert, badge and grouping differ?** An alert presents content according to system settings. A badge represents a count on the icon. Reconcile it with authoritative unread state so duplicate events cannot inflate it. A thread identifier groups related notifications visually. A category describes available actions. A provider collapse ID helps coalesce replaceable events. These identifiers have different jobs.

**Can we avoid the permission prompt?** Provisional authorization allows a limited quiet introduction under system policy. It does not provide unrestricted alerts. Critical alerts require special entitlement and permission. A marketing reminder or a routine order update is a poor reason to interrupt someone.

## Read the payload

A fictional alert payload for an order update follows. The provider sets the APNs request headers separately.

```json
{
  "aps": {
    "alert": {
      "title": "Pickup update",
      "body": "Open the app for the latest status."
    },
    "category": "PICKUP",
    "thread-id": "order-42",
    "mutable-content": 1
  },
  "orderID": 42,
  "revision": 9
}
```

**Why keep details out of the alert?** A lock screen can be visible to others. Treat custom fields as untrusted hints. Verify the active account and fetch current authorized state. A prior revision helps detect stale information when comparable server revisions exist.

**Can an extension update a picture before the alert appears?** A notification service extension can modify eligible remote alerts with mutable content. Create mutable content, validate the attachment source and size, download within the available budget and supply the best result through the completion handler. Coordinate expiration and success so the handler runs once. Make the original alert useful if the extension cannot finish.

**Is that the same as a content extension?** A content extension supplies custom presentation for supported categories when the system displays the expanded interface. It cannot be relied on to perform urgent processing. See [modifying delivered content](https://developer.apple.com/documentation/usernotifications/modifying-content-in-newly-delivered-notifications).

## Treat actions as requests

**How do I add an “Open order” action?** Register a UNNotificationCategory whose identifier matches the payload, define the UNNotificationAction and associate it with the category. Choose foreground or authentication requirements appropriate to the operation. Handle the selected action in the notification center delegate, including default taps and cold launch. Call the completion handler when handling is complete.

```swift
enum Destination: Equatable {
    case signIn, history, order(Int)
}
func route(orderID: Int?, visibleOrders: Set<Int>?) -> Destination {
    guard let visibleOrders else { return .signIn }
    guard let orderID, visibleOrders.contains(orderID) else { return .history }
    return .order(orderID)
}
assert(route(orderID: 42, visibleOrders: nil) == .signIn)
assert(route(orderID: 42, visibleOrders: [7]) == .history)
assert(route(orderID: 42, visibleOrders: [42]) == .order(42))
```

**What if the app is already open?** Decide in the foreground delegate whether a banner helps or duplicates the current screen. Update state once. Defer navigation until the scene and session are ready. If the action changes business state, authorize it on the server and deduplicate repeated requests. The local set above stands in for an already authorized lookup.

## Plan for missing delivery

**Can a silent push keep a database synchronized?** A background notification can request an opportunity to refresh. Configure the remote-notification background mode, use the background push type, priority 5 and a content-available value of 1 in aps for a background-only update. Keep the work bounded, update durable state and report completion. The system can delay, throttle or discard the notification.

**Is background app refresh a reliable timer?** No. Background execution depends on system policy, settings and available resources. A scheduled app refresh task and an incoming background push are separate opportunities. Support foreground catch-up from a durable cursor. Test with background refresh disabled and with no network. See [Apple's background notification guide](https://developer.apple.com/documentation/usernotifications/pushing-background-updates-to-your-app).

**What if the phone comes online an hour later?** Set apns-expiration to reflect business relevance. Zero requests immediate delivery without storage for later redelivery. Expiration cannot retract information already shown or replace a freshness check. Coalesce replaceable updates per order. Preserve distinct receipts where every event matters.

**How do you measure success?** Separate provider acceptance, invalid token rates, observed app receipts, opens and successful task completion. Record the denominator and avoid treating missing telemetry as proof of nondelivery. Compare end-to-end status age and duplicate alerts by version. Prefer fewer relevant alerts over repeated attempts to manufacture an open.

---

**Check yourself** — How can the provider report success while the customer never sees a pickup update?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Persistence](persistence.md) · [Next · Platform features](features.md)
