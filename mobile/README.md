# Checkout app (Flutter)

Emulator test harness for the "Apply coupon does nothing on mobile Safari" ticket
(see `../TICKET.md`). Two tabs:

| Tab | What it is | What it's for |
|---|---|---|
| **Web (WebView)** | The real web checkout from `../public`, in a WebView. Toggle **Fixed** / **Original (bug)**. A banner shows whether `coupon.js` loaded and which engine is running. | Reproducing the bug and verifying the fix on a real WebKit engine. |
| **Native** | The same checkout and coupon flow as Flutter widgets, calling the same `/api/coupons/validate` endpoint. | Testing the flow natively. Covered by widget tests. |

## 1. Start the checkout server (repo root)

```bash
npm install
```

```bash
npm start
```

It listens on port 3000. The app finds it automatically:
- iOS Simulator: `http://localhost:3000`
- Android Emulator: `http://10.0.2.2:3000` (the emulator's alias for your computer)

For anything else (a real phone, another port), pass the URL:

```bash
flutter run --dart-define=CHECKOUT_URL=http://192.168.1.20:3000
```

## 2. Run the app

```bash
cd mobile && flutter pub get
```

```bash
flutter emulators
```

```bash
flutter run -d <device-id>
```

## 3. Reproduce the bug: iOS Simulator (Mac + Xcode)

The bug only exists in WebKit **before iOS 16.4**. Use an iOS 15.x or 16.0–16.3 simulator:

1. Xcode → Settings → Components → **+** → choose an older iOS, e.g. **iOS 16.2** or **15.5**.
2. Xcode → Window → Devices and Simulators → Simulators → **+**, pick an iPhone with that iOS version.
3. `flutter devices`, then `flutter run -d <that simulator>`.

On the **Web** tab:

| Variant | Expected on iOS < 16.4 | Expected on iOS ≥ 16.4 |
|---|---|---|
| Original (bug) | Orange banner: `coupon.js FAILED to load`. Tapping **Apply coupon** just reloads the page, no message. Prices show `$1338.50` (no comma, which is another tell). | Green banner, works |
| Fixed | Green banner. `SAVE10` → `Coupon applied: you save $133.85.`, total `$1,204.65` | Same |

Safari Web Inspector works on the WebView in a debug build: Safari → Develop → Simulator → the page.
The console shows the actual `SyntaxError: Invalid regular expression: invalid group specifier name`.

## 4. Android Emulator

Android's WebView is Chromium, which has supported lookbehind since 2018. **Both variants work
there.** That's expected, and it's why the bug was iOS-only. Use Android to check the native
tab and that the web fix didn't break anything.

## Manual test checklist (both tabs, both platforms)

- [ ] `SAVE10` (any case, with spaces) → 10% off, total `$1,204.65`
- [ ] `WELCOME5` via the keyboard's **Go** key → total `$1,333.50`
- [ ] `NOPE` → "Coupon not found", total unchanged
- [ ] Empty field → "Enter a coupon code."
- [ ] Stop the server, try a code → Native: "Couldn't check the coupon…"; Web: page shows a load error
- [ ] Rotate the device and use the keyboard: button still visible and tappable

## Automated tests

```bash
flutter analyze
```

```bash
flutter test
```

These cover price formatting, the API client (request shape, 404, 500, network failure) and the
native checkout widget (tap, keyboard Go, unknown/empty code, offline, double-tap protection).
The WebView tab is not unit-testable, so it's covered by the manual steps above.
