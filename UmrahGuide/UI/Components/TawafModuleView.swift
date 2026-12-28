import SwiftUI

/// Reusable Tawaf Module shared between:
/// - Standalone "Tawaf Only" mode (ends cleanly once all 7 circuits complete)
/// - Full "Complete Umrah" workflow (embedded as Step 8)
struct TawafModuleView: View {
    let snapshot: TawafTrackerSnapshot
    let yemeniCompass: CompassYemeniSnapshot
    let yemeniDua: DuaItem?
    let madhhab: Madhhab
    let gender: PilgrimGender
    let palette: UmrahPalette
    let showTransliteration: Bool
    let isStandaloneMode: Bool
    let isGpsEnabled: Bool
    let isSimulatorRunning: Bool
    let onToggleGps: () -> Void
    let onToggleCompassRounds: () -> Void
    let onIncrementRound: () -> Void
    let onDecrementRound: () -> Void
    let onCalibrateYemeni: () -> Void
    let onAtYemeniThisRound: () -> Void
    let onClearYemeni: () -> Void
    let onOpenSupplications: () -> Void
    var onResetStandaloneTawaf: (() -> Void)? = nil
    var onFinishStandaloneTawaf: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Standalone Tawaf completion card — Tawaf Only ends right here!
            if isStandaloneMode && snapshot.isComplete {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(palette.primary)
                        Text("Tawaf Complete")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(palette.onPrimaryContainer)
                    }

                    Text("Taqabbalallahu minna wa minkum. You have completed all 7 circuits around the Kaaba. You may now pray 2 sunnah rak'ahs near Maqam Ibrahim and drink Zamzam.")
                        .font(.subheadline)
                        .foregroundColor(palette.onPrimaryContainer)

                    if onResetStandaloneTawaf != nil || onFinishStandaloneTawaf != nil {
                        HStack(spacing: 10) {
                            if let onResetStandaloneTawaf {
                                Button(action: onResetStandaloneTawaf) {
                                    Text("New Tawaf")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .foregroundColor(palette.primary)
                                        .background(palette.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(palette.primary.opacity(0.4), lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                            if let onFinishStandaloneTawaf {
                                Button(action: onFinishStandaloneTawaf) {
                                    Text("Done · Home")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(palette.primary)
                                        .foregroundColor(palette.onPrimary)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.primaryContainer)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(palette.primary, lineWidth: 1.5)
                )
            }

            // Surface Rabbana atina immediately at the top while at the Yemeni Corner
            // with a quick one-tap Complete Round button so the pilgrim never needs to scroll.
            if yemeniCompass.isYemeniDuaActive && !snapshot.isComplete, let yemeniDua {
                VStack(spacing: 10) {
                    DuaCardView(
                        dua: yemeniDua,
                        palette: palette,
                        showTransliteration: showTransliteration,
                        highlighted: true,
                        badgeText: "Recite Until Black Stone · Yemeni Corner"
                    )
                    Button(action: onIncrementRound) {
                        Text("Reached Black Stone · Complete Round \(snapshot.activeRoundNumber)")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(palette.primary)
                            .foregroundColor(palette.onPrimary)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("quick_complete_tawaf_round_button")
                }
            }

            TawafTrackerCardView(
                snapshot: snapshot,
                yemeniCompass: yemeniCompass,
                madhhab: madhhab,
                gender: gender,
                palette: palette,
                isStandaloneMode: isStandaloneMode,
                isGpsEnabled: isGpsEnabled,
                isSimulatorRunning: isSimulatorRunning,
                onToggleGps: onToggleGps,
                onToggleCompassRounds: onToggleCompassRounds,
                onIncrementRound: onIncrementRound,
                onDecrementRound: onDecrementRound,
                onCalibrateYemeni: onCalibrateYemeni,
                onAtYemeniThisRound: onAtYemeniThisRound,
                onClearYemeni: onClearYemeni,
                onOpenSupplications: onOpenSupplications
            )
        }
    }
}
