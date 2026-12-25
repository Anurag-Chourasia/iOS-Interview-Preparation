# A payment timed out. Did money move?

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#fintech)

A customer pays for a physical order. The phone loses connectivity after submission. Support sees an authorization and the app shows a failure. **Should Retry create another payment?** Start with what the client knows, which system can settle the question and what must survive a restart.

These are engineering interview exercises with fictional data. Real payment, identity, trading and custody obligations depend on the product, provider and jurisdiction. Verify those boundaries with qualified owners before deployment.

## Survive an unknown outcome

**What does secure payment processing look like?** The service computes the payable amount and currency from the authenticated basket. Use a supported provider SDK or wallet to collect payment details. Send the provider reference through the approved flow. The service verifies the result and commits fulfillment exactly once for that business operation. The screen displays the latest authorized status.

**What is tokenization?** A provider or payment network substitutes a reference for sensitive card details. The reference may be restricted to a merchant, channel or transaction. Treat it as sensitive. Tokenization can reduce exposure. It cannot by itself establish compliance with the [PCI Data Security Standard](https://www.pcisecuritystandards.org/standards/pci-dss/). Map who stores, processes or transmits account data, including support logs and vendors. Confirm the applicable assessment scope with the responsible parties.

**Where does 3-D Secure fit?** [EMV 3DS](https://www.emvco.com/emv-technologies/3d-secure/) supports cardholder authentication for remote card transactions. The issuer may require an additional challenge. Successfully completing a challenge does not establish capture or settlement. Resume the original operation and reconcile with the provider.

```swift
enum Phase: Equatable { case sending, unknown, confirmed, declined }
struct Attempt {
    let operation: String
    private(set) var phase: Phase = .sending
    mutating func lostConnection() {
        if phase == .sending { phase = .unknown }
    }
    mutating func resolve(id: String, accepted: Bool) {
        guard id == operation, phase == .unknown || phase == .sending else { return }
        phase = accepted ? .confirmed : .declined
    }
}
var attempt = Attempt(operation: "sample-42")
attempt.lostConnection()
attempt.resolve(id: "older", accepted: true)
assert(attempt.phase == .unknown)
attempt.resolve(id: "sample-42", accepted: true)
attempt.lostConnection()
assert(attempt.phase == .confirmed)
```

**Where is the actual guarantee?** This models a screen, not a transaction processor. Save an operation ID before sending, bind it to one authenticated intent and payload, and reuse it within the provider's documented retry contract. Enforce deduplication on the service. A fresh attempt after a timeout can double-charge. Real providers distinguish additional states such as authorized, captured, refunded and disputed. See this [provider-specific lifecycle](https://docs.stripe.com/payments/payment-intents).

## Reconcile the ledger

**What is double-entry bookkeeping?** A posting changes at least two accounts. For a balanced journal, total debits equal total credits in the relevant accounting unit. A toy signed representation can model that as a zero sum. A zero sum alone cannot verify account choice, authorization or duplicate prevention.

**What should history show?** Fetch authorized entries with stable transaction IDs, a consistent cursor, timestamps and status. Differentiate available balance, pending holds and posted movements. Link reversals to their originals. Avoid silently editing a historical transaction to make a discrepancy disappear.

**What if a webhook arrives twice or before the client returns?** The provider calls a server endpoint. Verify authenticity using its supported procedure, durably record the event, acknowledge promptly and process idempotently. Deduplicate event IDs and guard the underlying business transition. Different event IDs can refer to the same payment. Reconcile missing or conflicting events against provider state and settlement reports. See [webhook delivery guidance](https://docs.stripe.com/webhooks).

**What does instant mean?** A fast acknowledgement is a latency observation. The rail determines finality. Track unresolved transactions by age, compare provider totals and internal postings and give operations staff a controlled exception workflow. A dispute deserves a separate case, evidence handling, deadlines and status updates. Check the [provider's dispute process](https://docs.stripe.com/disputes).

## Preserve the smallest unit

**Why did splitting a bill lose a penny?** Rounding each share independently can change the total. For this exercise, divide nonnegative minor units equally and assign leftover units to recipients in agreed order.

```swift
func split(_ units: Int, among count: Int) -> [Int]? {
    guard units >= 0, count > 0 else { return nil }
    let share = units / count
    let extra = units % count
    return (0..<count).map { share + ($0 < extra ? 1 : 0) }
}
let shares = split(100, among: 3)!
assert(shares == [34, 33, 33])
assert(shares.reduce(0, +) == 100)
assert(split(100, among: 0) == nil)
```

**What did we assume?** A bounded recipient count, a single currency and a deterministic order. A real split may need weights, fees, partial refunds and a documented fairness policy. Use checked arithmetic and validate limits before allocating.

**Decimal or NSDecimalNumber?** Swift Decimal represents decimal quantities with finite precision. NSDecimalNumber is Foundation's object representation for decimal arithmetic and Objective-C interoperability. Neither chooses a rounding rule for you. Avoid a binary floating-point detour when parsing decimal prices.

```swift
import Foundation

let locale = Locale(identifier: "en_US_POSIX")
let source = Decimal(string: "10.00", locale: locale)!
let rate = Decimal(string: "1.2345", locale: locale)!
var raw = source * rate
var rounded = Decimal()
NSDecimalRound(&rounded, &raw, 2, .bankers)
assert(rounded == Decimal(string: "12.34", locale: locale)!)
let bridged = NSDecimalNumber(decimal: rounded)
assert(bridged.decimalValue == rounded)
```

**Which exchange rate?** The sample uses a hypothetical destination-per-source quote and half-even rounding. A real quote needs a pair and direction, provider, timestamp, expiry, applicable fees, precision and an agreed rounding stage. Bind confirmation to the displayed quote. If it expires, obtain a new one and disclose a changed amount. See [currency localization](localization.md#preserve-the-amount).

## Verify the person and intent

**Is a Face ID success enough to send money?** A local authentication result can gate an action or protected key. The service must authorize the specific account, recipient and amount. Invalidate confirmation when the payee changes. Secure sessions, minimize sensitive notifications and provide recovery for a lost device. See [the security exercises](security.md).

**What do KYC and AML mean for the app?** Customer identification and verification are part of a broader risk program. Anti-money-laundering controls may also involve monitoring, review and reporting. Requirements vary with regulated activity and local implementation. [FATF recommendations](https://www.fatf-gafi.org/en/topics/fatf-recommendations.html) are an international framework. Identify applicable local rules, the licensed entity and who owns each decision.

**How would you design document verification?** Explain purpose before collection. Collect only authorized fields, use an approved verification service, restrict access, avoid retaining images in caches or analytics, and represent pending review, rejection and retry separately. Plan for inaccessible capture flows and legitimate users without the expected document.

**How do you handle suspected fraud?** Combine server-side risk signals with proportionate checks. Track false positives and abandonment as well as confirmed fraud. Give authorized staff a review path. Protect sensitive internal reasons and never use a client-only verdict as the ultimate authority.

## Compare payment channels

**QR or NFC?** A QR code is a visual carrier for payment information or an intent reference. Validate format, issuer and expiry, resolve the intended payee through a trusted service and show the recipient and amount before confirmation. NFC is a short-range communication technology. Reading a tag alone is not a payment authorization. Use supported payment and acceptance programs. See [EMV QR guidance](https://www.emvco.com/emv-technologies/qr-codes/).

**How does Apple Pay fit?** Configure the merchant, entitlement and provider integration. Check capability, build a payment request with correct merchant, network, country, currency and summary information, then present the system authorization interface. Process the resulting payment token through the provider and return the appropriate status. Verify the payment on the service before fulfillment. [Apple Pay](https://developer.apple.com/documentation/passkit/apple-pay) and [digital StoreKit purchases](distribution.md#separate-payment-from-access) serve different purchasing contexts.

**Does a wallet pass move money?** A loyalty pass can identify a membership. Adding it to Wallet does not authorize a card transaction. Define whether the feature is a pass, payment initiation or an issuer integration before choosing an API.

**What about recurring payments and escrow?** For recurring charges use a supported provider agreement with clear terms, consent, cancellation and recovery for failed renewals. [Saving a payment method](https://docs.stripe.com/payments/save-and-reuse) is distinct from permission to charge it later. Escrow involves holding and releasing funds under agreed conditions. A local Boolean cannot create custody. Establish the regulated provider, release evidence, refund rules and dispute authority before designing the states.

## Keep market data separate from execution

**How do you display rapidly changing prices?** Keep a timestamped snapshot and sequenced updates, detect gaps and refresh after reconnecting. Coalesce visual ticks to protect rendering. Label delayed or stale data. A quote displayed on the phone is not an execution guarantee.

**Can I coalesce order updates too?** Preserve authoritative fills and reconcile partial execution, cancellation requests and remaining quantity. A cancel request can race with a fill. Show the latest confirmed state, reconcile after a timeout and require explicit review of changed order details. Keep trading authority with the approved service. See [Investor.gov's order type explanations](https://www.investor.gov/introduction-investing/investing-basics/how-stock-markets-work/types-orders).

**Staff round** — A payment report and the ledger disagree by one minor unit. Trace quote precision, fees, rounding stage, split remainder and duplicates. Keep the original evidence. Propose a correction entry and an automated invariant that would catch the discrepancy next time.

---

**Check yourself** — A customer sees a timeout and support sees an authorization. What state should the app show next?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · System design](design.md) · [Next · Large-scale systems](scale.md)
