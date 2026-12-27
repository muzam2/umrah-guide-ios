# Umrah Guide (iOS)

Clean, quiet, button-first SwiftUI Umrah companion following the complete step-by-step Umrah guide from `hajjumrahplanner.com`.

## Features
- **12-Step Guided Workflow & Checklist** from Ihram preparation through Halq/Taqsir, with context-aware Arabic, transliterated, and English duas.
- **Quiet Button-First Counters** for Tawaf (7 circuits, Istilam counter, Raml/Idtiba cues) and Sa'i (7 laps Safa ↔ Marwa, odd/even parity helper).
- **Optional Silent GPS Tracking** using CoreLocation: counts anti-clockwise Tawaf circuits around the Kaaba (or local practice loops), detects the Two Green Lights (*Milayn al-Akhdarayn*) during Sa'i, and provides a built-in GPS Walk Simulator in Settings.
- **Yemeni Corner (*Rukn al-Yamani*) Calibration:** Tap **Mark Yemeni Corner** on Round 1 to save its GPS location & bearing and receive silent haptic + visual reminders on Rounds 2–7. The *Rabbana atina* (2:201) dua appears only between Rukn al-Yamani and Hajar al-Aswad and clears automatically as soon as each round completes.
- **Madhhab & Pilgrim Tailoring:** Supports Hanafi, Maliki, Shafi'i, and Hanbali notes, Men/Women guidance, low-glare Night Mode, and Keep Screen Awake.

## Building & Sideloading
Compiled on GitHub Actions (`macos-15`) via XcodeGen (`project.yml`) as an unsigned `UmrahGuide.ipa` ready for SideStore / AltStore / Sideloadly.
