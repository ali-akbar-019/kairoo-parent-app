# KAIROO Parent — Flutter source package

A modular Flutter Android application source package for the KAIROO parent companion app. This package is designed to be merged into a **new Flutter project** created by Android Studio; it intentionally does not include generated `android/`, `ios/`, build output, Gradle caches, or `.dart_tool/`.

## What's included

- `lib/`: app entry point, routing, theme, reusable UI, demo service, hardware/cloud integration contracts, models and feature screens, including the KAIROO conversation playroom and Demo & Testing Lab.
- `assets/`: curated KAIROO robot renders, expression artwork, pairing illustration and learning visuals.
- `pubspec.yaml`: dependencies and asset declarations.
- `analysis_options.yaml`: Flutter lint configuration.
- `test/`: onboarding smoke test and local preference/consent persistence tests.
- `docs/`: architecture notes and a curated asset manifest.

## Install into a new Android Studio Flutter project

1. In Android Studio, create a new **Flutter** project.
2. Close the project or keep it open; extract this ZIP into the project root.
3. Allow the extracted `lib/`, `assets/`, `test/`, `pubspec.yaml` and `analysis_options.yaml` to merge/replace the generated equivalents.
4. In the project terminal, run:

   ```bash
   flutter pub get
   flutter run
   ```

5. Optional checks:

   ```bash
   dart format lib test
   flutter analyze
   flutter test
   ```

## Demo behaviour and integration boundaries

This is a local demonstration application. Parent sign-in, consent choices and child setup are local flows, not server-backed account operations. The parent PIN is stored with `flutter_secure_storage` and is required to open sensitive settings. Learning analytics and session history are sample data; pairing is a six-step guided simulation with device selection, discovery retry, a connection-failure preview and a temporary Wi-Fi form. Wi-Fi values are not transmitted or persisted. Other simple preferences are stored locally with `shared_preferences`. The device screen also supports a locally saved display name; it does not rename physical robot firmware or hardware.

**No physical robot is discovered or controlled.** No Bluetooth scan, Wi-Fi provisioning, robot command, microphone permission change, AI conversation, cloud authentication, or backend analytics call is performed. The UI deliberately labels these boundaries. The pairing walkthrough never marks a physical robot as connected; its final state confirms only that the demo walkthrough was completed. `lib/core/services/demo_service.dart` provides local preferences, while `lib/core/services/integration_contracts.dart` defines future adapter interfaces for Bluetooth discovery, robot connection and commands, Wi-Fi provisioning, AI replies, learning analytics, parent authentication and family cloud storage.

Before production release, integrate and test:
- Android Bluetooth permissions and a real BLE/device protocol.
- Wi-Fi provisioning and secure credential handling.
- Robot telemetry and command acknowledgement.
- Parent authentication, secure token storage and cloud APIs.
- AI conversation and learning content services.
- Real child-safe analytics, privacy policy, consent and data retention flows.
- Crash reporting, accessibility, localization and device-size testing.

## Assets

The package includes 12 selected original images from the supplied archive plus 6 expression crops derived from the original KAIROO LED-eye sheet. The transparent front robot render is preserved as RGBA. Original image proportions are retained; screens use `BoxFit.contain` or `BoxFit.cover` according to context. Unrelated assets were excluded. See `docs/ASSET_MANIFEST.md` for the curated asset inventory.

## Notes

- The app bundles Inter Regular, Medium, SemiBold, Bold and ExtraBold under the SIL Open Font License; see `assets/fonts/OFL-LICENSE.txt`.
- Sample child/parent names and activity statistics are illustrative and should be replaced with consented user data.
- A successful `flutter pub get`, analyzer run and emulator test must be performed in a Flutter SDK environment before production use. The current execution environment does not have the Flutter or Dart SDK installed, so no Flutter compilation, analyzer or widget-test run is claimed here.

## Product-plan interpretation

The supplied earlier *Zalibo Family App: Brand, UI/UX and Product Plan* describes an earlier Zalibo/Zibo naming direction and includes useful parent-app requirements such as consent, a parental gate, quiet hours, session summaries, privacy controls and a toy simulator. This implementation follows the current KAIROO name, robot renders and palette in the latest project brief. The present build includes the core parent app flows and a clearly labelled local demo; items requiring auditable consent records, account verification, real device telemetry, export/delete services or remote commands remain integration work rather than being represented as operational.

## Latest development update — Learning plan

The parent-facing Learning plan now stores its preferences locally: selected learning areas, a weekly focus skill, activity difficulty, and interests used for example ideas. These are parent preferences only; the app does not claim that a live AI lesson planner or curriculum service is connected. The plan settings are cleared when local app data is cleared.

### Latest development update — Guided lesson experience
- Activity detail pages now show a four-step lesson structure, target skill, objective, success rule, suggested duration and a parent-facing explanation of the learning sequence.
- Parents can advance or reset the lesson preview. Step completion is saved locally per activity title and restored when the page is reopened.
- The experience is explicitly a local preview; it does not claim that an AI lesson or physical robot session is running.


### Latest development update — Learning milestones and history
- Activity history now includes a locally persisted milestone overview for Stories, Science, Mathematics and Languages.
- Parents can see step counts and lesson completion status, reopen a lesson preview, or reset that lesson's local progress.
- The history page separates locally saved lesson-preview progress from illustrative dated session examples, so sample activity is not presented as real telemetry.
- Added service coverage for reading a multi-lesson progress snapshot and resetting a lesson.


### Latest development update — Family profile
- The family profile now uses the child's saved nickname for its avatar and shows the selected age band and language together.
- Added a direct edit action that refreshes the profile after returning from the protected child-profile editor.
- Clarified that language is a learning preference and does not override safety rules or parent-set limits.
- Parent account management remains labelled as unavailable until a real authentication service is integrated; no fake account editing flow is presented.
- Child nickname validation now requires at least two characters, and the language selector explains the Urdu/English/bilingual choices.


### Latest development update — Privacy centre
- Rebuilt the Privacy centre as an interactive parent-facing screen with editable Smart replies and Learning summaries preferences. Changes are persisted locally and can be revoked or re-enabled at any time.
- Added a local storage inventory for child profile fields, app preferences, lesson-progress entries and consent settings. Counts describe preference keys, not collected conversations or uploaded records.
- Clarified the boundary between app preferences and actual microphone permissions, hardware mute, cloud processing and server authentication.
- Expanded the local-data deletion confirmation to explain exactly what is cleared and what it cannot delete. Clearing local app data also clears the device-local parent PIN.
- These preferences are a product demonstration only, not a legal consent record or active permission to a connected service. No child audio or transcript is captured or transmitted by this build.

## Latest development update — Notification centre

The notification centre now demonstrates a persistent local inbox with read/unread state, category filters (all, unread, learning, device and reminders), notification detail sheets, contextual navigation, per-item archiving and a confirmed clear-inbox action. Read and dismissed IDs are stored in SharedPreferences and survive app restarts. Notification preferences now include learning summaries, achievements, an optional daily digest with a preferred time, connection status, battery reminders and quiet delivery. Important safety notices are described as a protected category rather than offering a misleading disable switch.

This remains a local demonstration: notification content is illustrative, and push delivery, digest scheduling, live battery telemetry and robot connection events require their respective platform/backend integrations.

### Latest development update — Parent access protection
- Parent PIN verification now records failed attempts in secure storage and applies a 60-second lockout after five consecutive incorrect entries.
- The lockout survives app restarts, displays a visible countdown, and resets after a successful verification or PIN replacement.
- This is a local parent-settings barrier only; it does not authenticate a cloud account.

- Added a parent-gated Change parent PIN screen in Settings. It validates the new 4–6 digit PIN and confirmation before replacing the secure value; the replacement also clears failed-attempt lockout metadata.


## Demo & testing experience

The Home screen now links to a parent-gated **KAIROO Playroom** and **Demo & Testing Lab**. The playroom provides a deterministic, text-only conversation simulation with sample child-safe educational replies and suggested prompts; it does not use the microphone, speaker, network or AI backend. The testing lab can load a repeatable sample profile, parent preferences, learning plan, lesson milestones and unread sample notifications, or clear app demo preferences while retaining the secure parent PIN.

Recommended first test: finish the local onboarding and set a parent PIN, open Settings → Demo & testing lab, load the sample dataset, then test the playroom, learning steps, progress/history, notification actions, parent controls, device pairing and diagnostics. Sample sessions and telemetry remain explicitly illustrative.


## Complete screen coverage update

The first-launch experience now has five onboarding slides and a dedicated local Parent profile setup step. The parent-facing route set now includes dedicated Account settings, Help and support, and About KAIROO pages instead of placeholder notices. The Learning plan now includes a sample lesson objective, four lesson steps, success rule, rationale, skill milestone bars, and a persisted pause-focus preference. Persona choices and their optional time-of-day schedule are saved locally. The Safety Report now presents all six planned guardrail layers, illustrative weekly check counts, a sample check result, privacy explanation, bad-answer reporting entry point, and a demo-only check action.

There are 34 registered navigation routes in this source package, including the four primary tab routes and parameterized activity/session detail routes. This count is route entries, not a claim that each is an independent full-screen design specification. All sample metrics, safety check results, persona settings and device states remain demo data. Real robot, cloud, voice/AI and push-notification integrations are not included.
