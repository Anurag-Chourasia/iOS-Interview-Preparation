# Same order, different language, different clock

[Study guide](../README.md) · [Roadmap](../ROADMAP.md) · [Find a question](../QUESTIONS.md#localization)

A customer reads the app in English, uses an Indian number format and schedules pickup at a London store. The receipt shows a rupee symbol for a purchase made in pounds. **Which setting should have decided the currency?** The transaction did. The locale tells you how to display it.

## Separate decisions before formatting

**What is internationalization?** Design the app so language, date order, plural rules, layouts and assets can vary. Localization supplies the actual translated copy, images and conventions for a particular audience. Designing a menu board with room for longer names is internationalization. Writing the French menu is localization.

| Decision | Authority | Counterexample |
|---|---|---|
| Language of instructions | Selected app localization and fallbacks | An English-speaking customer lives in Japan |
| Number and date presentation | Locale and user preferences | Two English readers expect different date orders |
| Currency and rounding | Product or payment contract | Changing region must not convert GBP into INR |
| Pickup time zone | Store or appointment contract | A traveler changes time zones after booking |
| Feature eligibility | Approved product rules and verified account or storefront context | Locale is user-selectable and cannot establish eligibility |

**What does a locale identifier encode?** It can include language, script and region, as in zh-Hant-TW. Locale.current reflects current settings when obtained. Use autoupdatingCurrent or respond to changes when live formatting needs to adapt. Rebuild cached strings when the inputs change.

## Give translators a complete thought

**Where do strings live?** A string catalog can collect localizable keys, translations, comments and variations. In older projects a Localizable.strings table maps keys to strings. NSLocalizedString resolves a key in a table and bundle. Supply a useful fallback and a comment that explains intent. A package needs its own resource bundle when the resources live there.

```swift
import Foundation

let pattern = NSLocalizedString(
    "pickup.receipt.summary",
    tableName: "Localizable",
    bundle: .main,
    value: "Order %1$@ at %2$@",
    comment: "Pickup summary. First placeholder is the order reference, second is the branch."
)
let rendered = String(format: pattern, locale: Locale(identifier: "en_GB"),
                      "42", "North")
assert(rendered.contains("42") && rendered.contains("North"))
```

This script exercises fallback formatting without a translated resource bundle. Positional substitutions let a translator change the order. Preserve placeholder types and test translations with realistic content. Concatenating “Order”, a number and “at” fixes one language's word order into the program.

**What if the same word appears twice?** “Order” can mean a purchase or a command. Use separate semantic keys and provide the screen context, space constraints and intended action. Translation memory can suggest a previously approved phrase. It cannot decide that a noun and verb mean the same thing.

**Why does count == 1 fail internationally?** Languages have different plural categories and rules for fractions. Add plural variations in a catalog or use a legacy stringsdict with the appropriate numeric type. Pass the actual count to localized formatting. Test zero, one, two and representative values chosen for the target language. Avoid assembling a number and an English suffix.

**How do I localize a storyboard?** Base internationalization keeps a shared layout with localized text resources for the scenes. Use constraints that accommodate expansion. Localize relevant assets and resources through the bundle. Text embedded in a bitmap needs its own replacement or a redesign with real text.

## Preserve the amount

**Why use NumberFormatter or a format style?** They apply region-specific separators, grouping and symbol placement. NumberFormatter is a configurable Foundation formatter. A format style is a convenient value-based alternative. Neither knows which currency the customer paid in unless you tell it.

```swift
import Foundation

func formatted(_ pence: Int, locale: Locale) -> String {
    let pounds = Decimal(pence) / 100
    return pounds.formatted(.currency(code: "GBP").locale(locale))
}
let uk = formatted(1250, locale: Locale(identifier: "en_GB"))
let france = formatted(1250, locale: Locale(identifier: "fr_FR"))
assert(uk.contains("12.50"))
assert(france.contains("12,50"))
```

**Could you reuse the division by 100 for every currency?** No. This helper explicitly accepts pence. Carry currency and scale with the amount, check the payment contract and use decimal or integer arithmetic with an explicit rounding policy. Formatting is the last step. Verify spoken output separately using the [checkout exercise](accessibility.md#name-the-action-and-its-state).

## Preserve the appointment

**Should I persist “10:30 AM”?** A confirmed instant needs an unambiguous timestamp. A repeating local schedule needs a calendar, named time zone and local components. An all-day event may be a calendar date without a corresponding universal midnight. Preserve the domain meaning.

```swift
import Foundation

let parser = ISO8601DateFormatter()
let instant = parser.date(from: "2026-07-01T09:30:00Z")!
func localHour(_ zone: String) -> Int {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: zone)!
    return calendar.component(.hour, from: instant)
}
assert(localHour("Europe/London") == 10)
assert(localHour("Asia/Kolkata") == 15)
let display = DateFormatter()
display.locale = Locale(identifier: "en_GB")
display.timeZone = TimeZone(identifier: "Europe/London")
display.timeStyle = .short
display.dateStyle = .medium
print(display.string(from: instant))
```

**What breaks at daylight saving boundaries?** A local time may occur twice or never. Decide whether to reject, shift or disambiguate it. Adding 86,400 seconds is different from asking the calendar for tomorrow at the same local time. DateFormatter can produce localized display text. For a wire format, use a parser configured for the exact service contract.

## Read the layout in both directions

**Should every icon flip in Arabic?** Use leading and trailing for directional layout. Natural text alignment follows writing direction where applicable. Test mixed-script content, reference numbers and punctuation. Mirror navigation arrows where meaning follows reading direction. Keep a real map or product logo oriented according to its content.

**How do I test before translations arrive?** Use pseudolocalization to expand strings, expose hardcoded text and exercise right-to-left layout. Try small screens, long names, accessibility text sizes and missing resource fallbacks. Pseudo-language tests cannot verify idioms, plural grammar or tone. Ask a fluent reviewer to complete the task in context.

**Can a setting switch languages at runtime?** Prefer system per-app language selection where it fits. If you support a live switch, explicitly propagate the chosen language and formatting locale, refresh cached strings and update UIKit and SwiftUI surfaces consistently. Changing a SwiftUI locale environment cannot retroactively translate a String already built in a service layer.

## Ship the translations

**How do translators receive changes?** Export localizations from Xcode. The localization catalog can include XLIFF, an interchange format carrying source and target text, metadata and placeholders. Send context and screenshots without customer information. Import returned translations, inspect diffs and build each affected flow. Preserve stable keys so translators can reuse reviewed work.

**Why is the store listing still English?** App Store Connect manages localized metadata independently of the app bundle. Localize the name, subtitle, description, keywords, screenshots and release notes as applicable. Check fallback storefront behavior and make sure local screenshots show features available to that audience.

Read [string catalogs](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog), [localization export](https://developer.apple.com/documentation/xcode/exporting-localizations), [Locale](https://developer.apple.com/documentation/foundation/locale) and [DateFormatter](https://developer.apple.com/documentation/foundation/dateformatter).

---

**Check yourself** — A customer in France buys a UK order. Which setting controls the currency and which controls the separator?

[Continue practice](https://anurag-chourasia.github.io/iOS-Interview-Preparation/) · [Progress help](../PROGRESS.md)

[Previous · Accessibility](accessibility.md) · [Next · Architecture and SOLID](architecture.md)
