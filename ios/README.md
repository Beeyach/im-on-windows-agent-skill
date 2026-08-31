# OpalTest — does Signulous carry the Family Controls entitlement?

A ~100-line SwiftUI app that answers one question: **can a Signulous-signed app
use Apple's Screen Time API?** If yes, a personal Opal-style blocker is buildable
with no $99/yr Apple Developer membership. If it passes, this app already *is* a
minimal blocker: pick apps, flip a toggle, they get the grey shield.

## The test (about 30 minutes)

1. On the Mac: `brew install xcodegen` (skip if installed)
2. `cd ios && ./make_unsigned_ipa.sh` → produces `OpalTest-unsigned.ipa`
3. Upload the IPA at signulous.com, sign it, install on the iPhone
4. Open OpalTest → tap **Request Screen Time access**

## Reading the result

| What happens | Meaning |
| --- | --- |
| System prompt appears, status flips to ✅ approved | **PASS.** Signulous carries the entitlement. Build the full blocker this way, $0 extra. Steps 2–3 in the app (pick apps → toggle shield) should immediately block for real. |
| App won't install, or request throws an error (shown in red in the app) | **FAIL.** Their profile doesn't include `com.apple.developer.family-controls`. The $99/yr membership is the only remaining path to a real shield. |

Worth doing in parallel: email Signulous support and ask
*"Do your signing profiles include the `com.apple.developer.family-controls`
(development) entitlement?"* — but trust the empirical result over their answer.

## Caveats

- **v0 scope:** manual on/off blocking only. Schedules ("block 9–5") and usage
  stats need a DeviceActivity extension — next step after the entitlement test
  passes, since extensions complicate re-signing.
- **Shared-cert risk:** Signulous signs with certificates they control. Apple
  occasionally revokes those; the app then stops opening until re-signed. For a
  blocker you rely on daily, that's a real (if occasional) failure mode the $99
  path doesn't have.
- **Don't test with a free Apple ID team in Xcode:** personal teams can't hold
  this entitlement, so Xcode will refuse to provision — that failure says
  nothing about Signulous.

## Xcode-only fallback (no Homebrew)

Make a new iOS App project in Xcode named OpalTest (SwiftUI, iOS 16+), drag in
the two files from `OpalTest/`, add the `OpalTest.entitlements` file under
Signing & Capabilities → Build Settings → Code Signing Entitlements, then
Product → Archive with signing disabled and zip the .app into `Payload/` as an
`.ipa` the same way the script does.
