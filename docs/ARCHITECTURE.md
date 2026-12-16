# Application architecture

## App entry and navigation

- `lib/main.dart` starts the app.
- `lib/app.dart` owns the `GoRouter` route table and `MaterialApp.router` configuration.
- `lib/features/navigation/app_shell.dart` owns the four primary destinations: Home, Learn, Progress and Device.
- `lib/features/sections.dart` is a small feature export barrel; screen implementations live in focused modules.

## Feature modules

- `home/home_learning_progress.dart`: dashboard, learning categories and sample progress charts.
- `device/device_screens.dart`: product views, pairing walkthrough, expressions, activity detail, parental controls and privacy centre.
- `family/family_screens.dart`: notifications, profiles, settings, history, learning plan, achievements and session details.
- `onboarding/onboarding.dart`: welcome, local sign-in demonstration, password recovery, parent PIN setup, consent and child profile setup/editing.

## Shared foundations

- `core/theme/app_theme.dart`: colour system, typography and Material 3 theme.
- `core/widgets/`: shared surfaces, buttons, headers, setting rows, metrics and parent gate guard.
- `core/services/demo_service.dart`: local preferences, consent choices and child profile persistence.
- `core/services/parent_gate_service.dart`: device-secured parent PIN storage.
- `core/services/integration_contracts.dart`: interfaces for future hardware and backend adapters.
- `models/demo_data.dart`: clearly illustrative learning sessions and chart values.

## Data and hardware boundary

The app deliberately uses local sample data. `DemoService` is the local adapter; it does not issue robot commands. The interfaces in `integration_contracts.dart` are the intended seams for future implementations. A real adapter should return confirmed device acknowledgements and telemetry before the UI displays a connected state or a successful hardware action.

The parent PIN is local device protection for sensitive app routes. It is not parent account authentication. Consent preferences are stored locally for demonstration and are not a legally auditable consent record until connected to an authenticated backend with versioning and server timestamps.

## Main route groups

- First launch: `/welcome` → `/signin` → `/parent-gate` → `/consent` → `/child-setup` → `/home`.
- Main tabs: `/home`, `/learn`, `/progress`, `/device`.
- Device: `/pairing`, `/expressions`, `/device-diagnostics`, `/activity/:title`.
- Parent-only: `/device-diagnostics`, `/controls`, `/privacy`, `/settings`, `/profile`, `/personas`, `/safety-report`, `/notifications`, `/notification-settings`, `/child-edit`, `/learning-plan`.
- Activity: `/history`, `/session/:index`, `/achievements`.

Parent-only routes use `ParentGateGuard`. The app does not request Bluetooth, location, microphone or nearby-device permissions until a real integration is implemented.

## Notification centre (local demo)

`DemoService` stores read and dismissed notification IDs plus notification preferences in `SharedPreferences`. `NotificationsScreen` combines those values with a small, stable set of illustrative parent alerts. The screen supports category and unread filters, a detail sheet with contextual navigation, per-item archiving, read-all and confirmed clear-inbox actions. Notification preference switches are persisted and applied when deciding which sample alerts appear. The home-screen bell derives its unread badge from the same local state. The notification route is protected by `ParentGateGuard` because the inbox may contain child-learning context.

No operating-system push permission, background scheduler, cloud notification provider, robot telemetry or live event stream is configured. The local digest time is a saved preference only; it does not schedule a delivery. The Privacy centre inventory also counts the stored read/archive ID collections so notification state is visible in the local-data summary.


### Device diagnostics and connectivity guidance
- Added a parent-gated Device Diagnostics screen with a setup-readiness checklist for Bluetooth permission, BLE discovery, robot handshake, Wi-Fi provisioning, battery telemetry and firmware reporting.
- Added expandable troubleshooting guidance for discovery, Wi-Fi setup and charging/response issues, plus a link back to the pairing walkthrough.
- The Run setup checks action reviews the local setup checklist only. It does not scan Bluetooth, inspect hardware, read battery state, provision Wi-Fi or send robot commands. All unavailable hardware checks remain explicitly labelled.

### Parent PIN protection
- The parent-only gate stores the PIN and failed-attempt metadata in platform secure storage.
- Five consecutive incorrect attempts trigger a 60-second lockout. The lockout deadline survives app restarts, and successful verification or PIN replacement clears the failure state.
- This local gate is an additional barrier around parent settings, not an account identity system or a replacement for device-level security.
- The parent PIN can be changed from Settings after the existing parent gate is passed. New PIN validation follows the initial setup policy and replacement resets the lockout state.
