# Little Lock 🔒

A personal app blocker with a husband-held unlock code, styled after Pocketbook
(cute pastel stationery, kawaii padlock with a bow and sparkles).

## v0.3 — the real shield (needs a paid Apple Developer team)

Now that the app signs under a real Apple Developer account, Little Lock uses
Apple's actual Screen Time API instead of the old Shortcuts bounce:

- **Grant access** — `FamilyControls` `.individual` authorization.
- **Pick apps** — Apple's real `FamilyActivityPicker`: every app on the phone,
  real names and icons, no hardcoded list.
- **The real grey shield** — `ManagedSettings` shields the chosen apps at the OS
  level. Opening one shows Apple's block screen, not a bounce.
- **His code lifts it** — a six-digit code (salted SHA-256, no recovery) opens a
  timed window (15 / 30 / 60 min, or until you lock it back). Editing the
  lockbox needs the code too.

Make it truly escape-proof: also set the iPhone's **Screen Time passcode**
(Settings → Screen Time) to his code — then Little Lock can't be deleted or its
access revoked without him, and that passcode is the always-there rescue.

## Build & run (on the Mac, from Xcode)

```bash
cd ios && brew install xcodegen   # once
xcodegen generate                 # writes LittleLock.xcodeproj
open LittleLock.xcodeproj
```

In Xcode:
1. Select the **LittleLock** target → **Signing & Capabilities**.
2. **Team** → pick Bill's team (he must have added your Apple ID to his
   Developer account, or you sign in with the account that can use it).
3. Confirm the **Family Controls** capability is listed (the entitlement file
   already declares it).
4. Plug in the iPhone, pick it as the run destination, press **Run**.

No Signulous, no re-signing every year from a service — a development build off a
real team is valid and installs straight to the phone. `make_unsigned_ipa.sh`
is kept only for the old service-signing path and isn't needed here.

The bundle id stays `com.personal.opaltest` forever so app data survives
rebuilds.

## Not yet in this build (next commit)

- **Scheduling** ("guard 9–6 automatically") — needs a `DeviceActivityMonitor`
  app-extension target; that's the next milestone now that real signing works.
- **A branded grey shield** — a `ShieldConfiguration` extension to make Apple's
  block screen match Little Lock's look.
