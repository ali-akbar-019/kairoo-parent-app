# KAIROO Parent App — Screen and Route Coverage

This package registers 34 GoRouter routes. Parameterized activity and session routes are counted once each; pairing and onboarding states are implemented inside their respective guided screens rather than as separate route entries.

| Route | Page / experience |
|---|---|
| `/welcome` | Five-step onboarding carousel |
| `/signin` | Parent sign-in and create-account local demo flow |
| `/parent-profile` | Parent profile setup |
| `/parent-gate` | Secure device-local parent PIN setup |
| `/change-parent-pin` | Protected parent PIN change |
| `/forgot-password` | Local password-recovery explanation/demo form |
| `/consent` | Privacy choices and consent explanation |
| `/child-setup` | Child profile creation |
| `/child-edit` | Protected child profile editing |
| `/home` | Parent dashboard, robot status, quick actions, sample activity |
| `/learn` | Learning categories, suggestions and activity entry points |
| `/activity/:title` | Activity detail and four-step guided lesson preview |
| `/progress` | Weekly sample progress, category distribution and achievements |
| `/history` | Saved lesson-preview milestones and illustrative session history |
| `/session/:index` | Session detail with sample duration and topics |
| `/achievements` | Sample learning milestones and achievement history |
| `/device` | Robot product views, device settings and local demo status |
| `/pairing` | Bluetooth explanation, discovery, selection, connection/error, Wi-Fi and completion walkthrough states |
| `/device-diagnostics` | Hardware integration readiness and troubleshooting checklist |
| `/expressions` | Six LED expression previews and selection |
| `/controls` | Listening preference, volume, daily limit and quiet hours |
| `/privacy` | Local data inventory, privacy preferences and deletion confirmation |
| `/notifications` | Notification inbox, filters, read/unread, details and archive actions |
| `/notification-settings` | Notification category and digest preferences |
| `/profile` | Family profile and child profile management |
| `/settings` | Settings hub and links to all parent settings |
| `/account-settings` | Parent account status, PIN/profile shortcuts and sign-out |
| `/personas` | Four persona styles and optional schedule, saved locally |
| `/learning-plan` | Lesson preview, rationale, steps, success rule, milestones and parent preferences |
| `/safety-report` | Six safety guardrail layers, sample check result and reporting entry point |
| `/playroom` | Local text-only conversation simulator with saved transcript |
| `/demo-lab` | Repeatable sample dataset load/reset and QA sequence |
| `/help-support` | FAQ and support navigation |
| `/about` | Product purpose, app version and integration status |

## Demo versus production

All requested parent-facing pages and local demo interactions are represented in the Flutter source. The app is not a finished hardware-connected production service: the robot Bluetooth protocol, Wi-Fi provisioning, telemetry, physical microphone/speaker controls, AI/voice backend, cloud authentication, push delivery and production safety monitoring were not supplied and are not simulated as successful live operations. All sample analytics, safety counts, session history and simulated conversation replies are labelled as demo data.
