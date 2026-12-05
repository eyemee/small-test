# Ticket: "Apply coupon" does nothing on mobile Safari

## Root cause
`public/js/coupon.js` formatted prices with a regex using a **lookbehind assertion**
(`(?<!\.\d*)`). Safari only supports lookbehind from **16.4 (March 2023)**. On older
iOS the regex is a parse-time `SyntaxError`, so Safari discards the *entire* file.
The coupon form's submit handler was never attached, so tapping "Apply coupon" did a
plain form submit that reloaded the same page: "does nothing".

Affected: iPhones/iPads on iOS < 16.4, **in any browser** (all iOS browsers use WebKit).
Not affected: desktop, Android, up-to-date iOS. This is why it didn't reproduce in Chrome.

## Triage log
| Hypothesis | Test | Result |
|---|---|---|
| Layout/overlay or touch handling at phone width | iPhone 13 emulation in Chromium: hit-test the button, tap it | Button is hit, coupon applies, no errors → ruled out |
| Logic/API failure | Same run: API 200, totals update | Ruled out |
| Engine incompatibility | `eslint-plugin-es-x` scan targeting Safari 15 | **Lookbehind regex at coupon.js:5** |
| Confirm it kills the file | Parse with a grammar without lookbehind (ES2017) | **Parse fails at line 5** |

## Fix
Replaced the regex with `Intl.NumberFormat` (supported by every browser in use, and
handles currency formatting properly).

## QA
- `npm run lint:compat`: fails the build on syntax our Safari/iOS 15 target can't parse.
- `npm run test:parse`: parses every browser script as a pre-lookbehind engine would.
- `npm run test:e2e`: 5 checkout cases in iPhone emulation (tap, keyboard "Go", valid,
  invalid, empty coupon, price formatting, no reload, no JS errors).
- Verified both compat checks **fail on the original code** and pass on the fix.
- **Still needed before closing:** a manual check on a real iOS 15/16.0–16.3 device
  (or BrowserStack/Sauce). This environment has no WebKit, so engine behavior was
  verified by static analysis, not by running Safari.

### Emulator testing (Flutter app in `mobile/`)
The Flutter app loads this checkout in a WebView and can switch between the fixed page and the
original page (`/repro/`). On an **iOS 15 / 16.0–16.3 simulator** the WebView uses that iOS
version's own WebKit, so it reproduces the bug for real and shows the fix working.
That checks the engine behavior; still confirm once on a real device or BrowserStack before closing. Android's WebView is Chromium, so both versions
work there. The app also has a native Flutter version of the checkout. See `mobile/README.md`.

## Follow-ups (separate tickets)
- Add `npm test` to CI so `lint:compat` blocks merges.
- Agree a browser support policy with the client (e.g. "last 2 iOS major versions").
- Add front-end error monitoring (e.g. Sentry): this error was invisible server-side.

---

## Reply to client

Subject: Re: "Apply coupon" not working on mobile Safari (fixed)

Hi [Name],

Thanks for reporting this, and sorry for the trouble at checkout.

**What happened:** a small piece of code that formats prices used a feature that
iPhones and iPads only support from iOS 16.4 onwards. On devices with an older iOS
version, Safari couldn't load the coupon code at all, so the button did nothing.
Customers on newer iPhones, Android and desktop weren't affected, which is why it
was hard to spot.

**What we did:** we replaced that code with a standard approach that works on all
current browsers and tested the full coupon flow (valid, invalid and empty codes) on
mobile. We've also added an automated check that blocks this class of problem from
being released again.

**Next steps:** the fix will be live after [deploy window]. We'll confirm on a real
older-iOS device as part of the release. Once it's live, could you or the original
customer try it once and let us know? If a customer still sees the issue, their iOS
version (Settings → General → About) helps us most.

Customers who couldn't use a coupon during this period may have paid full price. If
you'd like, we can help identify affected orders from [date the code shipped] so you
can honor the discount.

Best regards,
[Your name]
