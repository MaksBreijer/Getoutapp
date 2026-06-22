# GetOut

An aggressive anti-snooze alarm for iOS 26+. The only way to silence an alarm is to physically
walk to a paired NFC tag and scan it. Built on **AlarmKit**, **CoreNFC**, **SwiftData**, and the
**Screen Time API** (FamilyControls / ManagedSettings), with a fully native liquid-glass dark UI.

## Requirements

- Xcode 26+, iOS 26+ deployment target
- A **physical iPhone** for anything real: AlarmKit alerts, NFC scanning, and Screen Time
  shielding are all stubbed or unavailable in the simulator (the app detects this and offers
  fallbacks so the flows are still walkable).
- In **Signing & Capabilities**: select your team. The bundle id is `com.getout.app` — change it
  to your own. The **Family Controls** capability requires a one-time entitlement request from
  Apple for distribution builds (it works on a development build immediately).

Open `GetOut.xcodeproj`, select the `GetOut` scheme, run.

## Architecture

```
GetOut/
├── GetOutApp.swift                 App entry: SwiftData container + AppState injection
├── App/
│   ├── AppState.swift              Owns the services, idempotent bootstrap
│   ├── RootView.swift              Surface router (takeover ▸ onboarding ▸ dashboard)
│   └── Persistence.swift           Shared ModelContainer
├── Models/                         SwiftData @Models
│   ├── AlarmItem.swift             Alarm definition; id == AlarmKit alarm id
│   ├── PairedTag.swift             SHA-256 digest of the tag UID (raw key never stored)
│   ├── WakeRecord.swift            One row per cleared alarm + StreakCalculator
│   ├── UserConfig.swift            Onboarding state, snooze policy, Focus Block config
│   └── Weekday.swift               Bridges to Locale.Weekday for Alarm.Schedule
├── Services/
│   ├── AlarmService.swift          AlarmKit authorization, scheduling, anti-cheat loop
│   ├── NFCScanController.swift     One generic tag-UID reader (pairing + verification)
│   └── FocusShieldService.swift    Screen Time shielding after a verified wake
├── DesignSystem/                   Theme colors, glass cards, sunrise CTA, backgrounds
└── Features/
    ├── Onboarding/                 Welcome ▸ Motivation calculator ▸ NFC pairing
    ├── Dashboard/                  Streak card, alarm list/editor, settings sheet
    └── AlarmTakeover/              The blocking full-screen "scan to dismiss" surface
```

## How the anti-cheat works (all native)

1. **AlarmKit owns the alert.** Sound + Lock Screen presentation are system-level: they break
   through Silent mode and Focus, and keep firing even if the app is force-quit.
2. **Escort backups.** Every armed alarm is shadowed by pre-scheduled backup alarms at +3 and
   +7 minutes. They already sit in the system's alarm table, so stopping the primary from the
   Lock Screen buys at most three minutes of quiet — even with the app dead.
3. **Escape guard.** If the app observes an alarm leaving `alerting` without a verified scan,
   it schedules a one-off re-fire ~30 s later.
4. **Verified dismissal is the only true off switch.** `AlarmService.verifiedDismiss` — reachable
   only through a matching NFC scan — silences the cycle, defuses the guards, and re-arms the
   backups for the next occurrence (repeating) or retires them (one-shot).
5. **State restoration.** The in-flight alarm session id is persisted outside SwiftData. Any
   relaunch while a session is unverified drops straight back into the blocking takeover screen.
6. **Emergency snoozes** use AlarmKit's native countdown (`AlarmManager.countdown`), are capped
   by the user's own setting (0 = hardcore), and always break the streak.

Failsafe: if **no tag is paired** (fresh install, simulator), the takeover offers a deliberate
5-second hold-to-dismiss instead, so the user is never permanently locked out.

## Phase 2 (next)

- **App Intents:** `LiveActivityIntent` wired into `AlarmPresentation`'s stop/secondary buttons so
  the Lock Screen button launches directly into the in-app scanner — and so a Lock Screen "stop"
  is observable even when the app isn't running.
- **Live Activity widget extension** rendering `AlarmAttributes<GetOutAlarmMetadata>` for the
  Dynamic Island / Lock Screen countdown.
- **DeviceActivity monitor extension** for exact, app-independent Focus Block expiry.
- Custom alarm sound, streak history visualization, App Shortcuts.
