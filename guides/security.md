# A locked phone and a signed-out customer

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#security)

A courier app can refresh in the background. A customer signs out while a token refresh is in flight. The phone locks and the old refresh finishes. **Can the app quietly sign the customer back in?** The answer depends on session ownership, storage policy and the server's authorization checks. Face ID alone cannot settle any of those decisions.

The examples use fictional state. They neither prompt for biometrics nor read personal credentials. Run each independently with Swift 6 on macOS.

## Decide what a lock protects

**What belongs in Keychain?** Small secrets such as a refresh token or a key reference. Think of a bank locker. The locker has an owner, access rules and conditions under which it can be opened. A locker number in a preferences file does not establish permission.

For a generic password item, scope identity with a service and account. Use SecItemAdd to create it, SecItemUpdate to replace matching data, SecItemCopyMatching to retrieve it and SecItemDelete on sign-out. Check OSStatus. A missing item and an item inaccessible while locked require different recovery paths. Keep blocking calls away from UI work.

**Which accessibility policy fits?** A foreground-only credential can require an unlocked device. A ThisDeviceOnly variant limits migration. AfterFirstUnlock can allow reads while locked after the first unlock following restart. That expands the exposure window. Decide whether background refresh really requires that credential. Consider a separate limited capability instead. Review [Apple's accessibility classes](https://developer.apple.com/documentation/security/restricting-keychain-item-accessibility).

**Does a successful Face ID prompt protect the stored item?** LocalAuthentication can ask an LAContext whether a policy is available and then evaluate it with a clear localized reason. Handle user cancellation, lockout, unavailable enrollment and allowed fallback. Supply the Face ID usage description when applicable. A successful prompt in a view is separate from enforcing policy when a secret is read.

```swift
import Security

var creationError: Unmanaged<CFError>?
let access = SecAccessControlCreateWithFlags(
    nil,
    kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
    .biometryCurrentSet,
    &creationError
)
assert(access != nil)
```

This creates an access-control descriptor only. Use it as the item's kSecAttrAccessControl when adding a protected item. Avoid also specifying a conflicting accessibility attribute. The current biometric set ties access to the enrolled set. Enrollment changes can invalidate access. Plan a reauthentication and reprovisioning path. A passcode fallback requires a policy designed to permit it. Test on actual supported devices with informed participants.

**Is the Secure Enclave a database?** It is an isolated security subsystem supporting protected operations, including supported hardware-backed keys. It does not provide arbitrary storage for a customer's receipts. Keychain access controls, file protection and service authorization solve different problems. See [LocalAuthentication](https://developer.apple.com/documentation/localauthentication), [Keychain services](https://developer.apple.com/documentation/security/keychain-services) and [Secure Enclave](https://support.apple.com/guide/security/secure-enclave-sec59b0b31ff/web).

## Keep a session from returning

**What does OAuth give a native app?** Delegated access. For a native public client, use authorization code with PKCE through an external user agent such as ASWebAuthenticationSession. Generate a fresh verifier and challenge for the attempt, bind the response to the initiating request, validate state and redirect, and redeem the code per the provider's rules. Use OpenID Connect for identity when appropriate and a maintained client library. A client ID shipped in the app is public.

**Where does the password go?** Prefer provider-hosted sign-in. Avoid collecting or persisting the provider's password. Two-factor authentication requires independent factors, such as possession plus knowledge. Two passwords are still the same factor category. A local unlock gesture is not automatically proof that a remote service verified a second factor.

**What if five requests hit an expired token?** Coordinate a single refresh per session. Keep access tokens short-lived and narrowly scoped. Protect longer-lived refresh credentials in Keychain, use rotation or sender-constrained refresh tokens for public clients, and handle invalidation. Replay eligible requests at most once. A rejected scope is not fixed by refreshing repeatedly.

```swift
actor Session {
    private var generation = 0
    private var signedIn = true
    private var expiry: Int?

    func ticket() -> Int? { signedIn ? generation : nil }

    func signOut() {
        generation += 1
        signedIn = false
        expiry = nil
    }

    func signIn() {
        generation += 1
        signedIn = true
        expiry = nil
    }

    func accept(expiry: Int, for ticket: Int) -> Bool {
        guard signedIn, ticket == generation else { return false }
        self.expiry = expiry
        return true
    }
}
let session = Session()
let first = await session.ticket()!
await session.signOut()
await session.signIn()
let stale = await session.accept(expiry: 100, for: first)
let freshTicket = await session.ticket()!
let current = await session.accept(expiry: 200, for: freshTicket)
assert(!stale && current)
```

**What is missing from the example?** Only the in-memory commit is isolated. Make persistent credential writes and deletion follow the same ownership rule. If storage suspends, account for another sign-out at that boundary. Cancel outstanding work, clear account-scoped caches, revoke credentials where supported and reconcile interrupted rotation. Always authorize each operation on the service. A session generation is local bookkeeping.

Read [OAuth for native apps](https://www.rfc-editor.org/rfc/rfc8252.html) and [OAuth security best practice](https://www.rfc-editor.org/rfc/rfc9700.html).

## Protect the route and the payload

**Why use HTTPS if the customer already signed in?** Authentication identifies a principal. TLS protects the channel and authenticates the endpoint according to the trust policy. Use normal platform trust validation, retain App Transport Security protections, scope credentials to approved origins and avoid sending secrets through URLs. Never accept arbitrary certificates to work around a connection failure.

**Should every app pin certificates?** Pinning narrows which identities a client accepts. Use it for a documented threat or requirement. Apple's domain-specific identity pinning supports public key hashes for eligible leaf or authority identities. Plan replacements, backup pins, expiry monitoring, failure handling and rollout to installed clients before enabling it. A server rotation can otherwise disconnect customers who cannot update. See [Apple's pinning guidance](https://developer.apple.com/news/?id=g9ejcf8y).

**Symmetric or asymmetric?** Symmetric encryption uses a shared secret key. Asymmetric systems use a public and private key pair for operations such as signature verification or key agreement. A signature authenticates a message without concealing it. For stored data that requires application-level confidentiality and integrity, use an established authenticated encryption API and manage keys separately.

```swift
import Foundation
import CryptoKit

let key = SymmetricKey(size: .bits256)
let receipt = Data("Sample receipt".utf8)
let context = Data("sample-account/order-42/v1".utf8)
let sealed = try AES.GCM.seal(receipt, using: key, authenticating: context)
let restored = try AES.GCM.open(sealed, using: key, authenticating: context)
assert(restored == receipt)
```

The library generates the nonce here. Associated data is authenticated but remains visible if stored alongside the ciphertext. This demo discards its key when the process exits. A durable design needs a protected key lifecycle, versioning, recovery and a policy for unreadable data. See [CryptoKit](https://developer.apple.com/documentation/cryptokit).

## Decide what the client can know

**Can I hide a privileged API key in a configuration file?** Build-time injection keeps a secret out of source control but cannot make a shipped credential private. Keep privileged keys on the service. For public SDK identifiers use provider restrictions, quotas, environment separation and monitoring.

**Which guarantees come from signing and sandboxing?** Code signing ties executable integrity to a signing identity. A certificate binds identity information to a public key. A provisioning profile authorizes the applicable signing, app identity and capabilities for a distribution context. The sandbox limits resource access. Entitlements grant specific capabilities. None of these mechanisms can decide whether an authenticated user owns someone else's order.

**What about jailbreak detection, reverse engineering and obfuscation?** Treat distributed software as inspectable. Obfuscation can raise analysis costs and complicate crash symbolication. Device integrity signals can be incomplete or wrong. Use supported attestation where appropriate, verify it server-side and choose proportionate responses to risk. Preserve recovery paths for legitimate users. Keep access decisions and privileged secrets off the client.

**How does a widget receive a receipt safely?** Share the minimum display data through an appropriately scoped App Group. Restrict membership, validate schema and account ownership, clear old snapshots and consider lock-screen visibility. Keep credentials out of URL parameters and shared display files. Treat incoming links and extension payloads as untrusted inputs, even if they look like internal routes.

## Validate at the boundary

**Why validate input when Swift is typed?** A string can represent a route, a quantity or a search expression. Decoding it does not establish allowed length, syntax, ownership or meaning. Validate at the receiving boundary and enforce authorization again on the service.

```swift
import Foundation

func orderID(from url: URL) -> Int? {
    guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
          parts.scheme == "https", parts.host == "orders.example",
          parts.user == nil, parts.password == nil, parts.port == nil,
          parts.query == nil, parts.fragment == nil else { return nil }
    let path = parts.percentEncodedPath.split(separator: "/", omittingEmptySubsequences: false)
    guard path.count == 3, path[0].isEmpty, path[1] == "order",
          let id = Int(path[2]), id > 0, String(id) == path[2] else { return nil }
    return id
}
assert(orderID(from: URL(string: "https://orders.example/order/42")!) == 42)
assert(orderID(from: URL(string: "https://orders.example/order/0")!) == nil)
assert(orderID(from: URL(string: "https://orders.example/order/42/extra")!) == nil)
```

This intentionally accepts a narrow canonical format. A valid ID remains only a request to look up an order.

**How does this translate to SQLite?** Prepare a fixed statement such as `SELECT note FROM orders WHERE account_id = ? AND order_id = ?` and bind both values with SQLite's typed binding APIs. Obtain the account ID from the trusted session. For identifiers such as sort columns, select from a fixed mapping. Never build a query by concatenating text from the UI. See [SQLite binding](https://www.sqlite.org/c3ref/bind_blob.html).

**What can I log?** Record the operation category, coarse failure class and a scoped correlation identifier where permitted. Omit credentials, full URLs, customer notes and raw bodies. Apply the same policy to analytics, crash attachments and support exports. Review retention and who can read logs. Redacting only the console leaves other copies untouched.

## Review a release

**How would you use the OWASP Mobile Top 10 in an interview?** Start with the [2024 risk categories](https://owasp.org/www-project-mobile-top-10/) and translate them into questions about your app. The following groups cover all ten areas. Use [MASVS](https://mas.owasp.org/MASVS/) to define verifiable controls.

| Review area | Evidence to request |
|---|---|
| Credentials and authorization | Session expiry, account-switch and access-denial tests |
| Dependencies and build configuration | Reviewed dependency versions, release entitlements and production settings |
| Input and communication | Typed boundaries, TLS policy and handling of unexpected responses |
| Privacy and local storage | Data inventory, deletion behavior, backups and lock-state policy |
| Binary resilience and cryptography | Documented trust assumptions, maintained APIs and key lifecycle |

**What does a third-party SDK change?** It can introduce executable code, permissions, transitive packages, outbound data and licensing obligations. Record why it is needed, inspect its data practices and privacy manifest where applicable, verify source and version, and assign an update owner. Review the release artifact as well as the manifest. A pinned version can still need a security update.

**Staff follow-up** — A stricter lock policy breaks background refresh. Identify the minimum capability the background feature needs. Compare deferring work until unlock with issuing a narrower service credential. Measure missed updates and exposure, and document who owns the residual risk. Avoid weakening every credential for the sake of one optional refresh.

---

**Check yourself** — A token arrives after sign-out and another sign-in. What stops the older session from overwriting the new one?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Performance](performance.md) · [Next · Code quality](quality.md)
