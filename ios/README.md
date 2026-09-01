# Little Lock 🔒

A personal app blocker with a husband-held unlock code, styled after
Pocketbook (cute pastel stationery: Nunito-ish rounded type, cream paper,
washi cards, pink 3D buttons, kawaii padlock with bow and sparkles).

## Current edition: Shortcuts-bounce (works via Signulous)

The Signulous entitlement test came back **FAIL** — their signing can't carry
`com.apple.developer.family-controls`, so the true OS-level shield needs a
real Apple Developer account. Until then, Little Lock v0.2 blocks with the
"one sec" mechanic:

1. A Shortcuts automation ("When Instagram opens → Open URL
   `littlelock://blocked?app=instagram`") bounces you into Little Lock.
2. Little Lock shows the lock screen. Only the husband's six-digit code
   (stored salted+hashed, no recovery) opens a timed unlock window
   (15 min / 30 min / 1 hour), then everything bounces again.
3. In-app setup walks through picking apps, him setting the code, and the
   per-app automation recipes.

Honest limit: this edition is friction, not a fortress — automations live in
the Shortcuts app outside his code. The real shield arrives the moment the
app is signed by an account that can hold the Family Controls entitlement
(the old test lives on under the gear menu → "Screen Time test").

## Build → sign → install

```bash
cd ios && ./make_unsigned_ipa.sh
```

Upload `LittleLock-unsigned.ipa` to Signulous, sign, install **over** the
existing app (never delete it — same bundle id `com.personal.opaltest` keeps
your data across every re-sign; the bundle id keeps its original spelling on
purpose and forever, even though everything else is named LittleLock now).

## Files

- `project.yml` — XcodeGen definition (registers the `littlelock://` URL
  scheme the automations call)
- `LittleLock/` — SwiftUI sources: `Store.swift` (state + Pocketbook palette),
  `LockMark.swift` (the kawaii padlock), `HomeView`, `BlockedView`,
  `KeypadView`, `PickerView`, `SetupView`, `EntitlementTestView`
- `make_unsigned_ipa.sh` — builds the IPA with the entitlement ad-hoc-baked
  in, ready for any signing service
