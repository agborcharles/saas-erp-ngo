# ADR-002 — Defer Android Studio; use Expo Go on physical phone for early mobile development

**Status:** Accepted
**Date:** 2026-04-22
**Phase:** 0 (Dev Environment Setup)
**Decider:** agborcharles
**Supersedes:** N/A

---

## Context

The SaaS ERP Master Plan specifies that Phase 0 (Dev Environment Setup) installs the full Android mobile toolchain — Android Studio, JDK 17, Android SDK, Android Virtual Device (AVD), and the Expo CLI — so that React Native mobile work can begin in Phase 1.

The full Android Studio installation is approximately **4–6 GB of downloads** (Android Studio itself, platform tools, build tools, a system image for the emulator). For a developer on bandwidth-limited connectivity and/or limited time budget for Phase 0, this is a non-trivial cost.

Phase 1's mobile track consists of only two modules:
- Login screen (Google OAuth via Expo)
- Navigation shell (React Navigation stack + tabs)

Neither requires features beyond what Expo Go (a free app installed from the Play Store) supports out of the box.

## Decision

**Defer** the Android Studio installation. For Phase 1 mobile work, use **Expo Go installed on a physical Android phone**, connected to the development machine over the same Wi-Fi network, with live reload via QR code (`npx expo start`).

Revisit the Android Studio install decision at the earliest of:
- The first phase that introduces a native module not supported by Expo Go (likely Phase 2 barcode scanner or Phase 4+ SSL pinning), OR
- The point where physical-phone testing friction becomes a blocker to productivity.

When that point arrives, evaluate two replacement paths:
1. Install Android Studio locally (4–6 GB, local emulator).
2. Use EAS Build (Expo's cloud build service) for dev builds without local emulator.

A follow-up ADR will record whichever path is chosen.

## Rationale

1. **Phase 1 mobile scope genuinely does not need an emulator.**
   Expo Go fully supports: navigation, forms, network requests to Django API, Google OAuth redirects, secure token storage via `expo-secure-store`, push notifications. All of Phase 1's mobile requirements are within this envelope.

2. **Professional workflow reality.**
   Many production React Native teams use Expo Go for fast iteration and defer emulator work until a feature genuinely demands a custom native module. Installing Android Studio speculatively at the start of every project is not the industry norm.

3. **Bandwidth and disk efficiency.**
   4–6 GB of downloads, ~8–12 GB of installed disk space, for tooling that will sit idle for the next 4–6 weeks.

4. **Optionality.**
   EAS Build (Expo's cloud build) is a viable long-term alternative to local Android Studio. Deferring the local install keeps both doors open. Committing to Android Studio now forecloses the EAS-only path.

5. **No retrofit cost.**
   Unlike architectural decisions (multi-tenancy, auth), mobile tooling is orthogonal to application code. Installing Android Studio in Phase 2 is identical in effort to installing it in Phase 0. Only the timing changes.

## Consequences

### Positive

- Phase 0 finishes faster — one fewer lengthy install.
- Reduced Phase 0 bandwidth and disk footprint by 4–6 GB.
- Mobile development still begins on schedule in Phase 1 via Expo Go.
- Option to adopt EAS Build (cloud builds) stays open.

### Negative / Risks

- When Phase 2+ hits the first native-module requirement, Phase work pauses for a 1–2 hour Android Studio install (or an EAS Build onboarding).
- Testing the mobile app requires a physical Android phone with Expo Go installed. Developer must have such a phone available.
- Debugging mobile-specific issues may be slightly slower on Expo Go than on an attached emulator (e.g. react-devtools inspection is snappier against an emulator).

### Triggers that require revisiting this decision

This ADR should be superseded by a new ADR when any of these occur:
- A dependency is added that includes custom native iOS/Android code beyond what Expo ships (e.g. `react-native-ssl-pinning`, Bluetooth libraries, custom camera modules).
- A mobile test scenario requires features Expo Go cannot simulate (e.g. specific Android API level behavior, push notification sending from the device, Bluetooth pairing).
- More than three development sessions lose productivity due to physical-phone-testing friction.

## Implementation Notes

- Expo CLI will be installed as a **dev dependency** of the `mobile/` project in Phase 1, via `npx create-expo-app`. No global install required.
- Expo Go installation URL for the user: https://play.google.com/store/apps/details?id=host.exp.exponent
- When Phase 1 mobile work begins, a README section will be added to `mobile/` with step-by-step instructions for connecting a physical phone and running `npx expo start`.
- This ADR's "trigger" section will be reviewed at the end of each phase during the phase-close retrospective.

## Related decisions

- ADR-001 — Next.js 16 instead of Next.js 14
- (future) ADR-003 — Android Studio vs EAS Build when native tooling is eventually required

---

*Architecture Decision Records are short docs capturing why a non-obvious technical choice was made. They are versioned in `docs/adr/` and never rewritten — if a decision is reversed, a new ADR supersedes the old one.*
