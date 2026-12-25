# A green pipeline shipped the wrong build

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#ci-and-delivery)

The team tested commit A, merged a configuration change B and uploaded an archive rebuilt from the branch tip. The tests passed. Staging data appeared in the release candidate. **Which guarantee was missing?** Nobody proved that the signed artifact belonged to the revision and configuration they approved.

## Trace the artifact

**Where does CI end?** Continuous integration checks changes as they are integrated. Continuous delivery keeps a verified release ready to promote. Continuous deployment automates promotion through the configured gates. App review and storefront availability remain outside a build runner's control.

```mermaid
flowchart LR
    PR[Pull request] --> Checks[Build and isolated tests]
    Checks --> Merge[Protected revision]
    Merge --> Release[Release tests and archive]
    Release --> Verify[Inspect signed artifact]
    Verify --> Beta[TestFlight cohort]
    Beta --> Review[Review and promotion]
```

**How would you create the first iOS pipeline?** Commit a shared scheme, a test plan and dependency resolutions appropriate to the project. Select a compatible macOS runner, Xcode build and simulator runtime. Resolve dependencies, compile, run tests and keep the result bundle. Record the revision and environment. Make failures visible at the pull request.

**Can a simulator binary be promoted?** Device archives use different destinations, signing and potentially compilation conditions. Build the release candidate from the approved revision, test release behavior and inspect the artifact. Record its digest, version, build number, bundle IDs and signing metadata. Keep matching symbols for crash diagnosis. If any input changes, treat a rebuilt candidate as a new artifact.

```swift
struct Candidate {
    let revision: String
    let environment: String
    let build: Int
    let artifactID: String
}
func matchesApproval(_ candidate: Candidate, approved: Candidate) -> Bool {
    candidate.revision == approved.revision &&
    candidate.environment == approved.environment &&
    candidate.build == approved.build &&
    candidate.artifactID == approved.artifactID
}
let tested = Candidate(revision: "A", environment: "production", build: 82, artifactID: "one")
let rebuilt = Candidate(revision: "A", environment: "staging", build: 82, artifactID: "two")
assert(matchesApproval(tested, approved: tested))
assert(!matchesApproval(rebuilt, approved: tested))
```

**Is that a security check?** This is a policy model with fictional labels. In production the provenance must come from a trusted build system, with immutable artifact storage and verified identifiers. Two strings supplied by an untrusted job cannot authorize a release.

## Pick an orchestrator

**Do we need Fastlane if we have GitHub Actions?** A runner decides where work executes. An orchestrator schedules jobs and handles dependencies. Fastlane groups repeatable mobile development steps into lanes. You can call the same lane locally and in CI. Keep the underlying Xcode commands diagnosable.

| Option | First implementation | Ownership question |
|---|---|---|
| [GitHub Actions](https://docs.github.com/en/actions) | Trigger a read-only PR job on macOS and isolate promotion behind a protected environment | Who reviews workflow changes and pins external actions? |
| [Jenkins](https://www.jenkins.io/doc/book/pipeline/) | Define a Jenkinsfile and route Xcode stages to a labeled Mac agent | Who maintains agent images, plugins, keychains and cleanup? |
| [Bitrise](https://docs.bitrise.io/en/) | Select a compatible stack and compose build, test and artifact steps into workflows | How are stack updates and signing access reviewed? |

**What goes in a lane?** Give it a clear input, such as a scheme and destination, and a clear output, such as an xcresult. A conceptual lane plan for a team using Fastlane follows.

| Lane | Tool | Evidence |
|---|---|---|
| Verify | [scan or run_tests](https://docs.fastlane.tools/actions/scan/) | Test report and failing attachments |
| Sign | [match](https://docs.fastlane.tools/actions/match/) in read-only mode on CI | Expected signing identities and profiles available for the job |
| Package | [gym or build_app](https://docs.fastlane.tools/actions/gym/) | Archive, exported application and symbols |
| Capture | [snapshot](https://docs.fastlane.tools/actions/snapshot/) | Screenshots for selected devices and locales |
| Beta | [upload_to_testflight](https://docs.fastlane.tools/actions/upload_to_testflight/) | Processed build associated with the intended group |
| Store | [deliver](https://docs.fastlane.tools/actions/deliver/) | Reviewed metadata, screenshots and configured submission actions |

**Why can automated screenshots look wrong?** A UI test may capture a loading state or an old account. Seed deterministic fictional data, wait for a specific visible marker, pin locale and device and review each generated asset. Fastlane snapshot captures store imagery. Visual regression testing compares rendered states with approved baselines.

## Protect the signing boundary

**Should a pull request have the same credentials as release automation?** Code under review can execute during builds and tests. Keep untrusted jobs separate from signing, upload credentials and privileged caches. Use minimally scoped identities, protected release jobs, short-lived credentials where supported and isolated workspaces. Avoid printing secret values or attaching raw configuration files.

**How does match help?** It coordinates certificates and profiles through configured shared storage. Control both storage access and any required decryption credentials. Provision or renew through an authorized process. On a release runner, import the required identities into a temporary keychain, verify entitlements, archive and remove temporary signing material on success and failure. A read-only signing job should stop if assets are missing.

**How do you avoid the staging incident?** Map schemes to explicit build configurations and configuration files. Keep secrets out of source and remember anything compiled into the app can be inspected. Verify the exported app and each extension's identifiers, endpoints, entitlements and distribution settings. Branch names help route jobs but should never be the only authorization check.

**What if two jobs reserve the same build number?** Use an atomic allocator or a serialized release queue for each relevant app/version scope. Checking the latest uploaded build then adding one in two parallel jobs can collide. Record the assigned number before upload. On a retry, first reconcile whether the previous upload already succeeded.

## Speed up feedback without hiding failures

**What should we cache?** Begin with dependency downloads keyed by relevant lockfiles, toolchain, platform and architecture. Treat compiled outputs as more sensitive to environment differences. Keep trust boundaries separate. Test a clean build periodically and invalidate caches after incompatible environment changes.

**How do I diagnose a 20-minute check?** Separate runner queue time, dependency resolution, compilation, linking, simulator boot, test execution and upload. Shorten the longest dependent path first. Parallelizing three fast jobs cannot fix a blocked signing agent.

**Which tests can run together?** Run independent suites on separate destinations or workers. Give each shard unique users, directories, databases and ports. Balance by historical duration and merge all result bundles. Require every expected shard. A missing report is missing evidence.

```swift
func allPassed(expected: Set<String>, reports: [String: Bool]) -> Bool {
    !expected.isEmpty && Set(reports.keys) == expected && reports.values.allSatisfy { $0 }
}
let suites: Set<String> = ["checkout", "orders"]
assert(!allPassed(expected: suites, reports: ["checkout": true]))
assert(!allPassed(expected: suites, reports: ["checkout": true, "orders": false]))
assert(allPassed(expected: suites, reports: ["checkout": true, "orders": true]))
```

**What would a dashboard show?** Track time to first actionable failure, median and tail queue time, clean versus warm builds, flaky reruns, cost per successful build and release failures. A faster pipeline that silently skips checkout tests is a regression. Automatic tests give repeatable feedback when they cover the risks and produce enough evidence to debug.

## Promote and recover

**Are a tag, release and app version the same?** A Git tag names a revision. A hosting-service release can attach notes and artifacts to a tag. A store version is customer-facing and a build number identifies a build within its distribution context. Protect release tags from unexpected movement.

**What about semantic versioning?** [SemVer](https://semver.org/) describes breaking, backward-compatible feature and backward-compatible fix changes relative to a declared public API. A library can apply it directly. A consumer app still needs a separate product-version policy and must meet store version rules.

**How would you automate TestFlight?** On a verified release revision, select the exact exported artifact, use an authorized App Store Connect identity, upload and wait for processing. Distinguish successful upload, successful processing and actual tester availability. Assign the intended group and provide a focused test mission. Generate draft notes from reviewed changes since the last release, remove internal references and have an owner verify customer-facing claims.

**Can I roll back an installed build by reverting Git?** No. Pause further rollout when possible. Use a tested server-side switch for optional behavior, maintain compatibility with installed clients and ship a corrected build. Reverting code that expects an older database can make the incident worse. Run a migration recovery exercise before release.

**Principal follow-up** — Should every team adopt one pipeline? Standardize provenance, isolation, minimum checks and incident evidence. Pilot shared jobs with two different apps, compare support burden and recovery time, and allow documented exceptions for genuine platform differences. The goal is a release you can explain under pressure.

Practice with [the store submission chapter](distribution.md) and [the regression suite](testing.md).

---

**Check yourself** — Tests pass on one revision but the archive is rebuilt. What evidence ties approval to the actual artifact?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Code quality](quality.md) · [Next · App Store distribution](distribution.md)
