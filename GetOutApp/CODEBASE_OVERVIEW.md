# GetOut Codebase Overview

This document describes the complete repository as it exists today. It covers
the active iOS app, its build configuration, persisted data model, runtime
services, SwiftUI screens, assets, and the archived previous attempt that is
kept in the repository for reference.

## Product Summary

GetOut is a native SwiftUI alarm app for iPhone. Its core promise is that an
alarm cannot be truly dismissed until the user physically gets out of bed and
scans a paired NFC tag. The app combines:

- AlarmKit for system-level alarm scheduling and alert presentation.
- CoreNFC for reading the physical tag used as the wake-up key.
- SwiftData for app-local state such as alarms, settings, paired tag hashes,
  and wake history.
- FamilyControls and ManagedSettings for a post-alarm Focus Block that shields
  selected apps after the user clears an alarm.
- A dark, glass-styled SwiftUI interface built from a small local design
  system.

The active application code lives under `GetOut/`. The `_previous_attempt_GetOut/`
directory is not part of the current Xcode target and should be treated as
archived reference material.

## Repository Layout

```text
GetOutApp/
|-- README.md
|-- CODEBASE_OVERVIEW.md
|-- GetOut.xcodeproj/
|-- Config/
|   |-- Info.plist
|   `-- GetOut.entitlements
|-- GetOut/
|   |-- GetOutApp.swift
|   |-- App/
|   |-- Models/
|   |-- Services/
|   |-- DesignSystem/
|   |-- Features/
|   `-- Resources/
`-- _previous_attempt_GetOut/
```

### Root Files

- `README.md`: High-level product, setup, and architecture summary.
- `CODEBASE_OVERVIEW.md`: This detailed repository guide.
- `GetOut.xcodeproj/`: Xcode project for the active iOS app.
- `.claude/`: Local tool metadata. It is not used by the app runtime.
- `.DS_Store` files: Finder metadata. They are not app inputs.

## Build And Target Configuration

The project contains one native target named `GetOut`, producing `GetOut.app`.
The target uses Xcode's file-system-synchronized root group for the `GetOut/`
folder, so files in that directory are treated as the active app source group.

Important target settings from `GetOut.xcodeproj/project.pbxproj`:

- Product type: iOS application.
- Deployment target: iOS 26.0.
- Swift version: Swift 6.0.
- Target device family: iPhone only.
- Bundle identifier: `com.marcuswitkamp.GetOut`.
- Display name: `GetOut`.
- Version: marketing version `1.0`, build `1`.
- Interface style: dark.
- Supported orientation: portrait on iPhone.
- App icon asset name: `AppIcon`.
- Global accent color asset name: `AccentColor`.
- Entitlements file: `Config/GetOut.entitlements`.
- Info plist file: `Config/Info.plist`.
- Live Activities support flag is enabled in generated Info.plist settings.
- Swift approachable concurrency is enabled.

There are no Swift Package Manager dependencies declared in the project. The app
uses Apple frameworks directly.

## Configuration Files

### `Config/Info.plist`

This plist currently declares the AlarmKit usage description:

- `NSAlarmKitUsageDescription`: Explains that GetOut schedules wake-up alarms
  that break through Silent and Focus modes and can only be silenced by scanning
  the paired NFC tag.

Additional generated Info.plist keys are configured in the Xcode project rather
than in this file, including:

- NFC reader usage description.
- Live Activities support.
- Launch screen generation.
- Scene manifest generation.
- Dark interface style.
- Portrait orientation.

### `Config/GetOut.entitlements`

The active app requests:

- NFC reader session formats:
  - `NDEF`
  - `TAG`
- Family Controls entitlement:
  - `com.apple.developer.family-controls`

These entitlements support the NFC tag reader and Screen Time based Focus Block.

## Active App Architecture

The app has a simple vertical architecture:

```text
GetOutApp
  -> RootView
      -> AlarmTakeoverView, OnboardingFlowView, or DashboardView
  -> AppState
      -> AlarmService
      -> FocusShieldService
  -> SwiftData ModelContainer
      -> AlarmItem, PairedTag, WakeRecord, UserConfig
```

The app is intentionally service-light. `AppState` owns the long-lived runtime
services, while SwiftUI views read and write SwiftData directly through
`@Query` and `ModelContext`.

## App Entry And Routing

### `GetOut/GetOutApp.swift`

This is the SwiftUI app entry point. It:

- Creates one `AppState` with `@State`.
- Shows `RootView` in the only `WindowGroup`.
- Injects `AppState` into the SwiftUI environment.
- Forces a dark color scheme.
- Sets `.sunshine` as the app tint.
- Attaches the shared SwiftData container from `Persistence.container`.

### `GetOut/App/AppState.swift`

`AppState` is the top-level coordinator. It is marked `@MainActor` and
`@Observable`, which makes it suitable for SwiftUI environment injection.

It owns:

- `alarmService`: The app's AlarmKit scheduling and anti-cheat service.
- `focusShield`: The Screen Time shield service.

Its `bootstrap()` method is idempotent. On first launch it:

- Starts observing the system alarm table through `AlarmService`.
- Restores any active Focus Block through `FocusShieldService`.

### `GetOut/App/RootView.swift`

`RootView` decides which top-level surface is visible. Its routing priority is:

1. `AlarmTakeoverView` if `AlarmService.awaitingVerification` is true.
2. `OnboardingFlowView` if onboarding is incomplete.
3. `DashboardView` otherwise.

This priority is important. A ringing or unverified alarm session always wins,
including after app relaunch.

On task start, `RootView` ensures a `UserConfig` row exists and bootstraps
`AppState`. When the scene becomes active, it asks `FocusShieldService` to
restore or clear the Focus Block depending on its stored end date.

### `GetOut/App/Persistence.swift`

`Persistence` owns the shared SwiftData `ModelContainer`. Its schema contains:

- `AlarmItem`
- `PairedTag`
- `WakeRecord`
- `UserConfig`

The container is created once and attached at the app scene level. If container
creation fails, the app currently calls `fatalError`.

## Data Model

All active persisted models are SwiftData `@Model` classes under `GetOut/Models/`.

### `AlarmItem.swift`

`AlarmItem` represents a user-configured wake-up alarm.

Fields:

- `id`: Unique UUID. This also doubles as the AlarmKit primary alarm ID.
- `label`: User-visible alarm label.
- `hour`: Local wall-clock hour.
- `minute`: Local wall-clock minute.
- `repeatDayValues`: Stored weekday raw values, where 1 is Sunday and 7 is
  Saturday. An empty array means a one-shot alarm.
- `isEnabled`: Whether the app should keep the system alarm armed.
- `createdAt`: Creation timestamp.

Derived behavior:

- `weekdays`: Converts between raw integer storage and `[Weekday]`.
- `isRepeating`: True when at least one weekday is selected.
- `timeText`: Locale-formatted alarm time.
- `repeatText`: Human-readable repeat summary such as `Once`, `Every day`,
  `Weekdays`, `Weekends`, or a comma-separated list.

Important design choice:

- Only the primary alarm is represented in SwiftData. Backup and guard alarms
  are tracked in `UserDefaults` by `AlarmService.Registry`.

### `PairedTag.swift`

`PairedTag` represents the physical NFC tag used as the wake-up key.

Fields:

- `id`: Unique UUID.
- `name`: Display name, defaulting to `Wake-Up Tag`.
- `keyDigest`: SHA-256 digest of the raw tag identifier.
- `pairedAt`: Pairing timestamp.

Behavior:

- `matches(rawKey:)` hashes a newly scanned raw NFC identifier and compares it
  to `keyDigest`.
- `digest(of:)` computes the SHA-256 digest.

Security note:

- The active implementation stores a plain SHA-256 digest of the tag UID. The
  raw UID is not stored. The archived previous attempt used a per-install
  Keychain salt, but that salt mechanism is not present in the active app.

### `UserConfig.swift`

`UserConfig` is a singleton-style settings row. It stores onboarding state,
motivation data, emergency snooze policy, and Focus Block settings.

Fields:

- `hasCompletedOnboarding`: Controls routing out of onboarding.
- `minutesWastedInBed`: User's self-reported average wasted minutes from the
  motivation calculator.
- `maxEmergencySnoozes`: Allowed emergency snoozes per alarm session. `0` is
  hardcore mode.
- `focusBlockEnabled`: Whether to shield apps after a verified wake.
- `focusBlockMinutes`: Duration of the shield in minutes.
- `shieldedSelectionData`: JSON-encoded `FamilyActivitySelection`.

Derived behavior:

- `focusBlockDuration`: Converts `focusBlockMinutes` to `FocusBlockDuration`.
- `shieldedSelection`: Encodes and decodes `FamilyActivitySelection`.
- `isHardcore`: True when `maxEmergencySnoozes` is zero.
- Motivation projections:
  - `projectedHoursSavedPerMonth`
  - `projectedHoursSavedPerYear`
  - `projectedDaysReclaimedPerYear`

Static helper:

- `fetchOrCreate(in:)` returns the first config row or inserts a new default one.

### `WakeRecord.swift`

`WakeRecord` logs each cleared alarm session.

Fields:

- `day`: Start of the local day for the dismissal.
- `dismissedAt`: Exact dismissal timestamp.
- `firstScanSuccess`: Whether the first tag scan matched.
- `emergencySnoozesUsed`: Count used during the session.
- `clearedWhileRinging`: Whether the alarm was still actively ringing when
  verified.

Derived behavior:

- `isCleanWake`: True only when the first scan matched, no emergency snoozes
  were used, and the alarm was cleared while ringing.

`StreakCalculator` is also defined in this file. It derives:

- Current clean-wake streak ending today or yesterday.
- Best clean-wake streak across the stored records.

It does not persist counters. Streaks are derived from `WakeRecord` each time.

### `Weekday.swift`

`Weekday` is the app-level weekday representation.

Properties and behavior:

- Raw values follow Foundation's convention: Sunday is 1, Saturday is 7.
- Conforms to `Codable`, `CaseIterable`, `Identifiable`, `Comparable`, and
  `Hashable`.
- Bridges to `Locale.Weekday` for AlarmKit weekly recurrence.
- Exposes localized narrow and short symbols for weekday chips and summaries.
- `advanced(by:)` shifts weekdays across week boundaries. This is used when a
  backup alarm offset crosses midnight.

### `FocusBlockDuration`

`FocusBlockDuration` is defined in `UserConfig.swift`. It supports:

- 30 minutes.
- 45 minutes.
- 1 hour.

It is used by settings UI to map picker selections onto stored minute values.

## Services

The active runtime services live under `GetOut/Services/`.

### `AlarmService.swift`

`AlarmService` is the largest and most important service in the app. It wraps
AlarmKit authorization, scheduling, observation, emergency snoozing, verified
dismissal, and anti-cheat behavior.

It is `@MainActor` and `@Observable`.

#### Alarm Metadata

`GetOutAlarmMetadata` conforms to `AlarmMetadata`. It attaches a role to each
AlarmKit alarm:

- `primary`: The real user-created alarm.
- `backup`: An escort alarm scheduled a few minutes after the primary.
- `escapeGuard`: A one-off refire alarm scheduled after an unsanctioned stop.

This metadata is intended for a future Live Activity/widget extension.

#### Authorization

`ensureAuthorized()` mirrors `AlarmManager.shared.authorizationState` and
requests permission if it is `.notDetermined`. It returns whether the app is
authorized.

`AlarmServiceError.notAuthorized` supplies the user-facing error when alarm
permission is unavailable.

#### Observing The System Alarm Table

`startObserving()`:

- Processes the current `AlarmManager.shared.alarms` snapshot.
- Starts a task over `AlarmManager.shared.alarmUpdates`.
- Keeps app state synchronized with AlarmKit state.

`process(_:)`:

- If any alarm is `.alerting`, records its ID, sets `awaitingVerification`, and
  persists the pending verification ID.
- If the previous alerting alarm enters `.countdown`, marks the session as
  snoozing.
- If an alerting alarm disappears without being verified, schedules an escape
  guard.

This is the core runtime loop that makes leaving or stopping an alarm without a
scan temporary rather than final.

#### Scheduling

`arm(_:)` schedules:

- The primary alarm with role `.primary`.
- Backup alarms through `armBackups(for:)`.

`disarm(_:)` cancels:

- The primary alarm.
- Any registered backup alarms.

Backups are scheduled at `+3` and `+7` minutes from the primary alarm time.
Their IDs are not stored in SwiftData. They are stored in the private
`Registry` namespace in `UserDefaults`.

`shiftedTime(...)` handles offsetting backup alarms across midnight and shifting
repeat weekdays when needed.

#### Escape Guard

If the app observes an alarm leave `.alerting` without a verified scan and it is
not in a sanctioned countdown, `scheduleEscapeGuard()` creates a fixed one-off
AlarmKit alarm about 30 seconds later.

This is separate from the `+3` and `+7` backups. The guard exists for the case
where the app is alive and can detect an unsanctioned alarm stop.

#### Dismissal

`verifiedDismiss(in:)` is the only normal path that clears an alarm session. It:

1. Reads the system alarm table.
2. Marks alerting/countdown alarm IDs as verified so they do not trigger the
   escape guard.
3. Stops alerting or countdown alarms.
4. Cancels escape guards.
5. Fetches enabled `AlarmItem` records.
6. Re-arms backup alarms for repeating alarms.
7. Disarms and disables spent one-shot alarms.
8. Saves SwiftData.
9. Clears pending verification and snooze registry state.
10. Resets observable session state.

`failsafeDismiss(in:)` currently delegates to `verifiedDismiss(in:)`. It is used
when no NFC tag is paired, so the app can offer a deliberate hold-to-dismiss
fallback.

#### Emergency Snooze

`emergencySnooze()` uses `AlarmManager.countdown(id:)` for a five-minute
countdown. It increments the `Registry.snoozesUsed` value and updates
`snoozesUsedThisSession`.

Emergency snoozes do not verify the session. The alarm is expected to come back.

#### Durable Registry

The private `Registry` enum stores non-SwiftData runtime state in
`UserDefaults`:

- `alarm.pendingVerificationID`
- `alarm.guardIDs`
- `alarm.snoozesUsed`
- `alarm.backupIDs.<primary-id>`

These values survive app termination and support restoration of unverified alarm
sessions.

### `NFCScanController.swift`

`NFCScanController` is a generic CoreNFC tag UID reader used by onboarding,
settings, and alarm dismissal.

It is `@MainActor`, `@Observable`, and subclasses `NSObject` so it can act as an
`NFCTagReaderSessionDelegate`.

State is represented by `Phase`:

- `idle`
- `scanning`
- `read(Data)`: Raw unique tag key was read.
- `failed(String)`: User-facing failure message.

Behavior:

- `isAvailable` returns `NFCTagReaderSession.readingAvailable`.
- `beginScan(prompt:)` creates an `NFCTagReaderSession` for ISO 14443 and ISO
  15693 polling, sets the alert prompt, and starts scanning.
- `reset()` invalidates the current session and returns to idle.
- `uniqueKey(for:)` extracts the stable hardware identifier from supported tag
  families:
  - MiFare identifier.
  - ISO 15693 identifier.
  - FeliCa current IDm.
  - ISO 7816 identifier.

The controller deliberately reads tag identifiers rather than requiring an NDEF
payload, so blank compatible tags can be used.

### `FocusShieldService.swift`

`FocusShieldService` manages the post-alarm Focus Block with FamilyControls and
ManagedSettings.

It owns:

- A named `ManagedSettingsStore`.
- Authorization state.
- Optional shield end date.
- A task used to clear the shield while the app remains alive.

Behavior:

- `requestAuthorization()` asks `AuthorizationCenter` for individual
  authorization.
- `beginBlock(selection:minutes:)` shields selected apps, categories, and web
  domains, persists an end date, and schedules an in-process expiry task.
- `endBlock()` clears all ManagedSettings in the named store and removes the
  stored end date.
- `restoreIfNeeded()` clears expired blocks on launch/foreground or re-arms the
  timer for still-active blocks.

Current limitation:

- Exact expiry while the app is not running depends on the next launch or
  foreground restoration. The README notes a future DeviceActivity monitor
  extension as the app-independent solution.

## Design System

The active design system lives under `GetOut/DesignSystem/`.

### `Theme.swift`

Adds app-specific colors and style helpers:

- `Color.sunshine`: Primary yellow accent.
- `Color.ember`: Secondary orange accent.
- `Color.abyss`: Near-black background.
- `Color.abyssRaised`: Raised surface tone.
- `LinearGradient.sunrise`: Primary yellow-to-orange gradient.
- `LinearGradient.glassEdge`: Hairline glass edge gradient.
- `Font.clock(size:)`: Rounded bold font for clocks and stats.

It also adds `ShapeStyle` conveniences so views can use values such as
`.foregroundStyle(.ember)`.

### `GlassComponents.swift`

Defines shared UI pieces:

- `GlassCardModifier`: Frosted material background, gradient stroke, and shadow.
- `View.glassCard(cornerRadius:)`: Convenience modifier.
- `SunriseButtonStyle`: Primary full-width gradient CTA button.
- `ButtonStyle.sunrise`: Button style convenience.
- `IconBadge`: Rounded-square glass tile with a gradient SF Symbol.
- `ProgressDots`: Animated onboarding step indicator.

### `MidnightBackground.swift`

Defines the shared full-screen dark background. It layers:

- The `abyss` base color.
- Blurred ember and sunshine glow circles.
- A `glowIntensity` parameter used to intensify the alarm takeover background.

## Features And Screens

The active UI is organized by product surface under `GetOut/Features/`.

## Onboarding

Onboarding is a three-step flow:

1. Welcome.
2. Motivation calculator.
3. NFC pairing.

### `OnboardingFlowView.swift`

Owns the onboarding step state:

- `.welcome`
- `.calculator`
- `.pairing`

It displays `ProgressDots`, transitions between step views, and sets
`UserConfig.hasCompletedOnboarding` to true when finished.

### `WelcomeStepView.swift`

The first onboarding screen introduces the app. It contains:

- Animated sunrise mark.
- Product name and promise.
- Three feature rows:
  - Unmissable alarms.
  - NFC-only stop behavior.
  - Focus Block.
- A `Get Started` button.

### `MotivationCalculatorStepView.swift`

The second onboarding screen asks how many minutes the user wastes in bed after
an alarm. It:

- Uses a slider from 5 to 90 minutes in 5-minute increments.
- Shows projected hours per month.
- Shows projected hours per year.
- Shows projected waking days reclaimed per year.
- Saves `UserConfig.minutesWastedInBed`.

This screen has local projection math that mirrors the persisted computed
properties on `UserConfig`.

### `NFCPairingStepView.swift`

The third onboarding screen pairs the physical NFC tag. It:

- Uses `NFCScanController`.
- Deletes any existing `PairedTag` rows.
- Inserts a new `PairedTag` with a SHA-256 digest of the scanned raw key.
- Shows simulator/non-NFC fallback copy and allows continuing without a tag if
  scanning is unavailable.
- Requests AlarmKit authorization after successful pairing or fallback
  completion.

If the user continues without pairing a tag, the alarm takeover later uses its
hold-to-dismiss failsafe.

## Dashboard

The dashboard is the normal post-onboarding surface.

### `DashboardView.swift`

Displays:

- Header with app name, date, and settings button.
- `StreakCard`.
- Alarm list.
- Empty alarm state.
- Floating `New Alarm` button.

It uses SwiftData queries for:

- `AlarmItem`, sorted by hour and minute.
- `WakeRecord`.

It manages sheets for:

- Creating a new alarm.
- Editing an existing alarm.
- Settings.

Alarm row behavior:

- Tapping opens the editor.
- The toggle enables/disables the alarm.
- Enabling saves SwiftData, then calls `AlarmService.arm`.
- If arming fails, the toggle is reverted and an alert is shown.
- Disabling calls `AlarmService.disarm`.
- Context menu delete disarms, deletes the record, and saves.

### `StreakCard`

`StreakCard` is defined inside `DashboardView.swift`. It derives:

- Current clean-wake streak.
- Best clean-wake streak.

It uses `StreakCalculator` and `WakeRecord` rather than stored counters.

### `AlarmEditorView.swift`

Creates or edits an `AlarmItem`. It provides:

- Wheel-style time picker.
- Label text field.
- Weekday chips for repeat selection.
- Summary text for one-shot versus repeating behavior.

Save behavior:

1. Reads hour and minute from the selected date.
2. Creates a new `AlarmItem` or mutates the existing one.
3. Trims and stores the label.
4. Stores selected weekdays.
5. Forces `isEnabled = true`.
6. Inserts new records when needed.
7. Saves SwiftData.
8. Calls `AlarmService.arm`.
9. Dismisses on success or shows a scheduling error.

### `SettingsSheet.swift`

Settings are grouped into three sections.

Emergency Snoozes:

- Shows the current allowance or hardcore mode.
- Uses a stepper from 0 to 3.
- Saves `UserConfig.maxEmergencySnoozes`.

Post-Alarm Focus Block:

- Toggles `UserConfig.focusBlockEnabled`.
- Requests Screen Time authorization when enabling.
- Shows a segmented duration picker when enabled.
- Opens the Family Activity picker to choose apps/categories/domains.
- Saves the encoded `FamilyActivitySelection`.

Wake-Up Key:

- Shows current paired tag information, if any.
- Shows no-tag fallback warning when no tag is paired.
- Allows pairing or re-pairing through `NFCScanController`.
- Deletes existing tags and inserts the new digest on successful scan.

## Alarm Takeover

### `AlarmTakeoverView.swift`

This is the blocking full-screen UI shown whenever
`AlarmService.awaitingVerification` is true. It has no normal dismissal path.

It uses:

- `AppState` for services.
- `ModelContext` for recording wake outcomes.
- `@Query` for paired tags and user config.
- `NFCScanController` for tag verification.

Displayed states:

- `GET OUT.` when actively ringing.
- `SNOOZING.` during a sanctioned emergency snooze countdown.
- `NOT SO FAST.` when an unverified alarm session was restored after relaunch.

Controls:

- A large scan button starts NFC scanning.
- Wrong-tag scans show an error, reset the scanner, and mark first scan failure.
- If no tag is paired, a deliberate 5-second hold-to-dismiss button appears.
- If ringing and emergency snoozes remain, an emergency snooze button appears.
- If hardcore mode is enabled and ringing, no snooze button appears.

Dismissal flow:

1. User scans a tag.
2. `verify(rawKey:)` checks it against stored `PairedTag` rows.
3. On match, `completeDismissal(firstScanSuccess:)` captures session details.
4. `AlarmService.verifiedDismiss(in:)` clears the alarm cycle.
5. A `WakeRecord` is inserted.
6. SwiftData is saved.
7. If Focus Block is enabled, `FocusShieldService.beginBlock` shields the
   selected apps for the configured duration.

The wake record marks a clean wake only if the first scan succeeded, no
emergency snoozes were used, and the alarm was cleared while ringing.

## Active Runtime Flows

### First Launch And Onboarding

```text
GetOutApp
  -> RootView task
      -> UserConfig.fetchOrCreate
      -> AppState.bootstrap
      -> AlarmService.startObserving
      -> FocusShieldService.restoreIfNeeded
  -> RootView sees onboarding incomplete
  -> OnboardingFlowView
      -> WelcomeStepView
      -> MotivationCalculatorStepView saves minutesWastedInBed
      -> NFCPairingStepView scans and stores PairedTag digest
      -> AlarmService.ensureAuthorized
      -> UserConfig.hasCompletedOnboarding = true
  -> DashboardView
```

### Creating Or Editing An Alarm

```text
DashboardView
  -> AlarmEditorView
      -> user chooses time, label, repeat days
      -> save AlarmItem in SwiftData
      -> AlarmService.arm
          -> ensure AlarmKit authorization
          -> schedule primary AlarmKit alarm
          -> schedule backup alarms at +3 and +7 minutes
          -> store backup IDs in UserDefaults
```

### Normal Alarm Dismissal

```text
AlarmKit alarm enters alerting
  -> AlarmService.process sees .alerting
      -> alertingAlarmID set
      -> awaitingVerification = true
      -> pending verification ID stored
  -> RootView switches to AlarmTakeoverView
  -> user scans tag
  -> NFCScanController reads raw UID
  -> PairedTag.matches verifies digest
  -> AlarmService.verifiedDismiss
      -> stop alerting/countdown alarms
      -> cancel escape guards
      -> re-arm backups or retire one-shot alarms
      -> clear registry state
  -> WakeRecord inserted
  -> optional FocusShieldService.beginBlock
  -> RootView returns to dashboard
```

### Emergency Snooze

```text
AlarmTakeoverView
  -> user taps emergency snooze
  -> AlarmService.emergencySnooze
      -> AlarmManager.countdown
      -> snooze count stored
      -> session remains unverified
  -> AlarmService.process sees countdown and sets isSnoozing
  -> AlarmKit refires after 5 minutes
```

Emergency snooze breaks a clean-wake streak because the wake record stores a
nonzero `emergencySnoozesUsed`.

### Escape Attempt

```text
AlarmKit alerting alarm disappears without verified scan
  -> AlarmService.process sees previous alerting ID was not verified
  -> if it is not countdown, schedule escape guard
  -> one-off guard alarm refires about 30 seconds later
```

Independently, the primary alarm also has pre-scheduled backup alarms at +3 and
+7 minutes.

### Post-Alarm Focus Block

```text
AlarmTakeoverView completeDismissal
  -> WakeRecord saved
  -> if UserConfig.focusBlockEnabled
      -> FocusShieldService.beginBlock
          -> shield selected apps/categories/domains
          -> persist shield end date
          -> schedule in-process expiry
```

On app launch or foreground, `RootView` calls `restoreIfNeeded()` so expired
blocks are cleared and still-active blocks get an in-process timer again.

## Resources

### `GetOut/Resources/Assets.xcassets`

The asset catalog contains:

- `AccentColor.colorset`: Universal sRGB accent color matching sunshine yellow.
- `AppIcon.appiconset`: Placeholder universal iOS 1024x1024 app icon slot.
- `Contents.json`: Standard asset catalog metadata.

No image assets beyond the app icon placeholder and accent color are present.
Most UI visuals are generated through SwiftUI shapes, materials, gradients, and
SF Symbols.

## External Framework Usage

The active app imports these Apple frameworks:

- `SwiftUI`: UI, app entry, environment, sheets, animation.
- `SwiftData`: local persistence models, queries, model context.
- `Observation`: observable service/state objects.
- `Foundation`: dates, UUIDs, data, user defaults, formatting.
- `AlarmKit`: system alarm scheduling, alarm updates, countdown, presentation.
- `CoreNFC`: physical tag scanning.
- `CryptoKit`: SHA-256 hashing of NFC tag identifiers.
- `FamilyControls`: Screen Time authorization and app/category/domain
  selection.
- `ManagedSettings`: applying and clearing shields.

## Current Gaps And Future Hooks

The README and comments identify several future areas:

- App Intents or Live Activity intents for Lock Screen buttons that route
  directly into the in-app scanner.
- Live Activity widget extension using `GetOutAlarmMetadata`.
- DeviceActivity monitor extension for exact Focus Block expiry while the app is
  not running.
- Custom alarm sound.
- Streak history visualization.
- App Shortcuts.

Additional current codebase facts:

- There is no test target in the Xcode project.
- There is no widget extension target yet.
- There is no DeviceActivity extension target yet.
- There is no Swift package manifest.
- `_previous_attempt_GetOut/` is not referenced by the active project group.

## Archived Previous Attempt

The `_previous_attempt_GetOut/` folder contains an older implementation path.
It is useful for reference, but it is outside the current Xcode project's
file-system-synchronized `GetOut/` group and is not part of the active build.

### Archived Layout

```text
_previous_attempt_GetOut/
|-- App/
|-- DesignSystem/
|-- Features/Onboarding/
|-- Managers/
|-- Models/
|-- Persistence/
`-- Resources/
```

### Archived App Layer

- `App/GetOutApp.swift`: Older app entry.
- `App/AppState.swift`: Older route-based app state with routes for launching,
  onboarding, main, and alarm-ringing states.
- `App/RootView.swift`: Older root router. It contained placeholders for the
  main dashboard and full NFC scan loop.

The previous attempt persisted ring state in `UserProfile` and used route
switching rather than the active app's simpler derived routing from
`AlarmService.awaitingVerification` and `UserConfig.hasCompletedOnboarding`.

### Archived Models

- `Models/AlarmModel.swift`: Older alarm model. It included per-alarm sound,
  snooze policy, focus duration, focus-block flag, and a separate optional
  `alarmKitID`.
- `Models/UserProfile.swift`: Singleton profile for onboarding, motivation,
  persisted streak counters, and active ring state.
- `Models/WakeEvent.swift`: Older wake history model with alarm ID, clean wake
  flag, snooze count, and time-to-clear.
- `Models/PairedTag.swift`: Older paired-tag model storing salted hex hashes of
  tag identifier and optional NDEF payload hash.
- `Models/Enums.swift`: Older shared enums for weekdays, focus duration,
  emergency snooze policy, and alarm ring state.

Key differences from the active models:

- The active app uses `AlarmItem`, `UserConfig`, and `WakeRecord` instead of
  `AlarmModel`, `UserProfile`, and `WakeEvent`.
- The active app derives streaks from records instead of persisting current and
  longest streak counters.
- The active app uses the `AlarmItem.id` directly as the primary AlarmKit ID.
- The active app stores a raw SHA-256 digest of the NFC UID, while the archived
  model used a per-install salt from Keychain.

### Archived Managers

- `Managers/AlarmScheduler.swift`: Older AlarmKit wrapper focused on
  authorization, schedule construction, presentation, and sound selection. It
  did not contain the active app's backup-alarm and escape-guard loop.
- `Managers/FocusBlockManager.swift`: Older Screen Time manager that imported
  `DeviceActivity` and attempted to schedule auto-lift monitoring for focus
  blocks.
- `Managers/StreakManager.swift`: Older imperative streak updater that inserted
  `WakeEvent` rows and updated counters on `UserProfile`.
- `Managers/GetOutAlarmMetadata.swift`: Archived AlarmKit metadata type.

### Archived Persistence

- `Persistence/ModelContainer+GetOut.swift`: Older SwiftData schema and helper
  methods for loading the singleton profile, paired tag, and enabled alarms.
- `Persistence/TagSecretStore.swift`: Keychain-backed per-install salt used by
  the archived tag hashing approach.

### Archived Design And Onboarding

The archived design system and onboarding files are earlier versions of the
active UI:

- `DesignSystem/Theme.swift`
- `DesignSystem/GlassComponents.swift`
- `DesignSystem/Backgrounds.swift`
- `Features/Onboarding/WelcomeView.swift`
- `Features/Onboarding/MotivationCalculatorView.swift`
- `Features/Onboarding/NFCPairingView.swift`
- `Features/Onboarding/OnboardingContainerView.swift`
- `Features/Onboarding/OnboardingViewModel.swift`

They follow the same broad product direction but are superseded by the active
files under `GetOut/Features/Onboarding/` and `GetOut/DesignSystem/`.

### Archived Resources

- `Resources/Info.plist`
- `Resources/GetOut.entitlements`

These correspond to the older attempt's configuration and are not the active
project configuration. The active configuration is under `Config/`.

## File-By-File Active Source Index

### App

- `GetOut/GetOutApp.swift`: App entry, environment setup, model container.
- `GetOut/App/AppState.swift`: Owns app-wide services and one-time bootstrap.
- `GetOut/App/RootView.swift`: Top-level surface routing.
- `GetOut/App/Persistence.swift`: Shared SwiftData model container.

### Models

- `GetOut/Models/AlarmItem.swift`: Persisted alarm definitions.
- `GetOut/Models/PairedTag.swift`: Persisted NFC tag digest and match helper.
- `GetOut/Models/UserConfig.swift`: Singleton user settings and onboarding row.
- `GetOut/Models/WakeRecord.swift`: Wake history and streak calculation.
- `GetOut/Models/Weekday.swift`: Weekday value type and AlarmKit bridge.

### Services

- `GetOut/Services/AlarmService.swift`: AlarmKit scheduling, observation,
  backups, escape guards, snoozes, and verified dismissal.
- `GetOut/Services/NFCScanController.swift`: CoreNFC tag UID scanner.
- `GetOut/Services/FocusShieldService.swift`: FamilyControls and ManagedSettings
  shield management.

### Design System

- `GetOut/DesignSystem/Theme.swift`: Colors, gradients, and clock font helper.
- `GetOut/DesignSystem/GlassComponents.swift`: Glass card, CTA button, icon
  badge, and progress dots.
- `GetOut/DesignSystem/MidnightBackground.swift`: Shared dark glowing
  background.

### Onboarding

- `GetOut/Features/Onboarding/OnboardingFlowView.swift`: Three-step flow owner.
- `GetOut/Features/Onboarding/WelcomeStepView.swift`: Intro screen.
- `GetOut/Features/Onboarding/MotivationCalculatorStepView.swift`: Wasted-time
  calculator and config save.
- `GetOut/Features/Onboarding/NFCPairingStepView.swift`: NFC pairing and alarm
  authorization prompt.

### Dashboard

- `GetOut/Features/Dashboard/DashboardView.swift`: Main alarm list and streak
  dashboard.
- `GetOut/Features/Dashboard/AlarmEditorView.swift`: Create/edit alarm sheet.
- `GetOut/Features/Dashboard/SettingsSheet.swift`: Snooze, Focus Block, and tag
  settings.

### Alarm Takeover

- `GetOut/Features/AlarmTakeover/AlarmTakeoverView.swift`: Blocking scan-to-
  dismiss alarm surface.

### Resources

- `GetOut/Resources/Assets.xcassets/Contents.json`: Asset catalog metadata.
- `GetOut/Resources/Assets.xcassets/AccentColor.colorset/Contents.json`:
  Accent color.
- `GetOut/Resources/Assets.xcassets/AppIcon.appiconset/Contents.json`: App icon
  slot.

## Development Notes

- Use a physical iPhone for real AlarmKit, NFC, and Screen Time behavior.
- The simulator can walk parts of the UI, but NFC scanning is unavailable and
  the app falls back to no-tag behavior.
- Alarm state restoration depends on both AlarmKit observation and the
  `UserDefaults` registry in `AlarmService`.
- Backup alarms and guard alarms are deliberately not SwiftData records.
- Focus Block selection is stored as encoded `FamilyActivitySelection` data.
- The active app currently has no automated tests, so changes to scheduling,
  persistence, and dismissal logic should be manually verified carefully on
  device.
