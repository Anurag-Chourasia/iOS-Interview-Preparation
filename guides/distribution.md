# From a signed build to a working purchase

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#app-store-distribution)

A release candidate installs on a developer's phone. A beta tester cannot install it. Another tester pays for premium access and still sees the paywall. Start with the failing boundary. Installation, distribution, payment and entitlement are separate decisions.

## Identify the build

**What does signing prove?** Picture a sealed parcel and a guest list. The signature ties the parcel to a signing identity and protects its integrity. A provisioning profile describes the allowed application, signing and capability context. A valid signature cannot make an unauthorized capability valid.

**How do you obtain a distribution identity?** For manual management, an authorized team member creates a certificate signing request, requests the appropriate distribution certificate through the developer account and installs the issued certificate with its matching private key. The certificate alone cannot sign a build. With automatic signing, Xcode can manage eligible signing resources. With manual signing, the team owns profile selection, renewal and distribution to authorized builders.

| Audience | Route | Investigate first |
|---|---|---|
| Developer debugging a device build | Development signing for a registered device | Team, device registration and development entitlements |
| Small registered device pool | Ad Hoc distribution | Device membership and distribution profile |
| Beta cohort | TestFlight | Build processing, group assignment and review state |
| Public customers | App Store | Approved version, release settings and availability |
| Eligible organization's own employees | Authorized in-house enterprise distribution | Program eligibility, internal controls and certificate lifecycle |

**What about notifications?** Enable the Push Notifications capability for the app ID and verify the signed app's entitlement. A provider server authenticates to APNs using a supported token-based key or a provider certificate with its private key. For certificate-based authentication, obtain a certificate for the app's push service, install it on the provider, monitor expiration and rehearse rotation. Keep provider credentials off devices. Verify topic, token and environment together.

**How can staging accidentally ship?** A scheme can archive a build configuration different from the one used for local runs. Separate identifiers, backend hosts, entitlements and configuration files as needed. Inspect the final archive. An environment label in Settings proves little about the actual destination.

```swift
struct Build {
    let bundle: String
    let apiHost: String
    let debugMenu: Bool
}
func releaseCandidate(_ build: Build) -> Bool {
    build.bundle == "example.Pickup" &&
    build.apiHost == "api.example" && !build.debugMenu
}
let wrong = Build(bundle: "example.Pickup", apiHost: "staging.example", debugMenu: false)
let expected = Build(bundle: "example.Pickup", apiHost: "api.example", debugMenu: false)
assert(!releaseCandidate(wrong) && releaseCandidate(expected))
```

This policy checks three supplied fields. A real release check must read the artifact, inspect extensions too and verify functional behavior against the intended environment.

## Run a useful beta

**How do you use TestFlight?** Upload a uniquely numbered build, wait for processing, resolve compliance questions and assign it to groups. Give testers a concrete mission such as “Start a purchase, interrupt the app and relaunch”. Record build, device, OS and expected outcome with each report.

**Internal or external?** Internal testing supports up to 100 eligible App Store Connect team members. External testing supports up to 10,000 testers by invitation or public link. Plan for TestFlight review of the first external build. Subsequent builds can also require review. Do not grant administrative access merely to recruit a tester. Apple's [TestFlight overview](https://developer.apple.com/testflight/) lists eligible roles and current limits.

**What did a successful beta prove?** Only what that cohort exercised. Check supported older devices, accessibility settings, languages and interrupted network conditions. Beta commerce uses a test environment, while other services may still reach production. Never infer that every backend is isolated from a sandbox purchase.

## Submit and recover

**Where does App Store Connect fit?** It holds app records, metadata, builds, review submissions, pricing, availability, beta groups, purchases and analytics. A working archive is only one input.

1. Verify the release archive and upload it using a supported workflow. Select the processed build for the intended app version.
2. Supply accurate metadata, current screenshots, privacy disclosures, age rating, export compliance and purchase details as applicable.
3. Give reviewers functional access through an approved demo path, instructions for nonobvious flows and a reachable backend. Keep credentials out of public repositories.
4. Review the selected items, submit for review, monitor feedback and verify the intended release option after approval.

**How long does review take?** Processing, review and availability are separate waits. Apple's published aggregates cannot guarantee a particular build's deadline. Allow time for a correction and resubmission. For a genuinely urgent qualifying issue, request expedited review with the specific impact and timeline. Approval is discretionary.

**The app was rejected. Now what?** Read the cited guideline, reproduce the reviewer's path with the submitted build and distinguish missing information from a binary defect. Supply accurate clarification or submit the corrected material. Appeal a disagreement with evidence. Check the current [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) for safety, performance, business, design and legal requirements in context.

## Separate payment from access

**What product is being sold?** A consumable such as a pack of digital credits can be used up. A non-consumable unlock persists, subject to changes such as refunds. An auto-renewable subscription provides access over a changing eligibility period. A non-renewing subscription has its own duration and renewal responsibilities. Choose based on the actual product and applicable storefront rules.

**How do you deliver a StoreKit purchase?** Configure product IDs and pricing, load products with StoreKit and present localized information. Handle cancellation and pending approval separately. On success inspect verification, establish the right account and grant the correct benefit durably before finishing a handled transaction. Observe transaction updates for changes that happen outside the immediate purchase call. Reconstruct applicable rights from current entitlements and service records.

**What does receipt validation mean today?** Verify signed transaction evidence through supported StoreKit or server verification APIs. Check app, product, environment and relevant transaction state. A local flag such as premium = true cannot account for expiration or revocation. Current entitlements alone cannot reconstruct a balance of spent consumables.

```swift
struct CreditLedger {
    private(set) var delivered: Set<UInt64> = []
    private(set) var credits = 0

    mutating func deliverVerifiedPack(transaction: UInt64) {
        if delivered.insert(transaction).inserted { credits += 5 }
    }
}
var ledger = CreditLedger()
ledger.deliverVerifiedPack(transaction: 81)
ledger.deliverVerifiedPack(transaction: 81)
assert(ledger.credits == 5)
ledger.deliverVerifiedPack(transaction: 82)
assert(ledger.credits == 10)
```

**Where does this break?** Killing the app loses the set. Persist the transaction ID and balance update atomically under a uniqueness constraint, scoped to the appropriate account and environment. A crash between granting and finishing can cause redelivery. Reprocessing the same verified transaction must have the same effect as processing it once.

**How would you diagnose a subscriber stuck on the paywall?** Compare verified product and account association, subscription state, expiration, revocation, billing retry or grace conditions and the last server reconciliation. Check the transaction listener and whether the UI observes updates. Offer a user-initiated restore path where appropriate. Avoid collecting raw signed payloads in support logs.

**Can a promotional offer unlock access directly?** Configure the offer and check eligibility. Obtain the required authorization through a trusted service for the selected StoreKit API, apply the purchase option and still process the verified transaction. An offer changes commercial terms. It does not establish ownership.

Read [current entitlements](https://developer.apple.com/documentation/storekit/transaction/currententitlements) and [transaction updates](https://developer.apple.com/documentation/storekit/transaction/updates).

## Explain the listing

**How do I make a good screenshot?** Capture real flows at supported sizes with fictional data. Start with the user outcome, use readable localized text and verify crops on target device classes. Avoid showing unsupported features. A translated binary and translated store metadata are separate deliverables.

**What is App Store optimization?** Separate discovery from conversion. Research accurate terms for the title, subtitle, category and keyword field. Compare search impressions with product-page visits and downloads. Apple's [search guidance](https://developer.apple.com/app-store/search/) describes multiple factors. Avoid claiming a guaranteed ranking formula.

**How do you know a new first screenshot helped?** Use [Product Page Optimization](https://developer.apple.com/app-store/product-page-optimization/) to compare the original against up to three treatments. Change one meaningful variable, define conversion and guardrails beforehand, and wait for adequate evidence. A campaign sending high-intent customers to a [custom product page](https://developer.apple.com/app-store/custom-product-pages/) creates a different audience. Comparing that group directly with general traffic can misattribute the lift.

## Decide what ships

**What does bundle mean here?** An application bundle packages executable code, resources and metadata. Use Bundle APIs for resource lookup and localization. An App Store app bundle is a commercial grouping of eligible apps. Clarify which meaning the interviewer intends before discussing file paths or pricing.

**Why does a customer's download differ from the archive?** App thinning can deliver device-specific variants. Use asset catalogs and inspect thinned release estimates. Bitcode was an intermediate representation in earlier Apple distribution workflows. It is a historical concern for modern iOS submissions. See [Xcode 14 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-14-release-notes).

**How should optional maps or lessons arrive?** Consider [Background Assets](https://developer.apple.com/documentation/backgroundassets) for supported systems. Version content, verify readiness, handle unavailable space and let users retry. Preserve the minimum experience needed to launch without a successful download. Do not treat downloadable content as a channel for changing executable behavior.

**A device lacks the feature. Should installation fail?** Declare a required capability only when the app cannot function without it. Check optional hardware, API availability and authorization separately at runtime. A supported camera with permission denied is different from a device without that camera.

---

**Check yourself** — A purchase succeeds and the app closes before finishing the transaction. How do you avoid double credit?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · CI and delivery](delivery.md) · [Next · System design](design.md)
