import SwiftUI

struct SaiTrackerCardView: View {
    let snapshot: SaiTrackerSnapshot
    let gender: PilgrimGender
    let palette: UmrahPalette
    let isGpsEnabled: Bool
    let isSimulatorRunning: Bool
    let onToggleGps: () -> Void
    let onIncrementLap: () -> Void
    let onDecrementLap: () -> Void
    let onOpenSupplications: () -> Void

    private var gpsLabel: String {
        switch snapshot.signalQuality {
        case .simulated: return "GPS Simulator Active"
        case .activeMakkah: return "GPS Tracking · Mas'a"
        case .activeLocal: return "GPS Tracking · Local"
        case .searching: return "GPS Locking…"
        case .weak: return "Indoor GPS · Use Buttons"
        case .off: return "Enable GPS Tracking"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(snapshot.isComplete ? "SA'I COMPLETE" : "CURRENT LAP")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(palette.primary)
                        .tracking(0.5)
                    Text(snapshot.isComplete ? "7 of 7 Done" : "Lap \(snapshot.activeLapNumber) of 7")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(palette.textPrimary)
                        .accessibilityIdentifier("sai_lap_title")
                }

                Spacer()

                Text(snapshot.isComplete ? "Finished at Marwa" : "\(snapshot.direction.fromLabel) → \(snapshot.direction.toLabel)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(palette.onPrimaryContainer)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(palette.primaryContainer)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            // 7-lap indicator
            HStack(spacing: 6) {
                ForEach(1...7, id: \.self) { lap in
                    let isDone = lap <= snapshot.completedLaps
                    let isCurrent = !snapshot.isComplete && lap == snapshot.activeLapNumber
                    Capsule()
                        .fill(isDone ? palette.primary : (isCurrent ? palette.gold : palette.surfaceVariant))
                        .frame(height: 8)
                }
            }

            if !snapshot.isComplete && (isGpsEnabled || isSimulatorRunning) {
                ProgressView(value: snapshot.currentLapProgress)
                    .tint(palette.primary)
            }

            if snapshot.inGreenLightsZone {
                HStack(spacing: 10) {
                    Image(systemName: "figure.run")
                        .foregroundColor(palette.primary)
                    Text(
                        gender == .men
                            ? "Two Green Lights — Sunnah for men to jog moderately if space allows."
                            : "Two Green Lights — Women continue walking at a normal pace."
                    )
                    .font(.subheadline)
                    .foregroundColor(palette.onPrimaryContainer)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.primaryContainer)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(palette.primary, lineWidth: 1)
                )
            }

            Text("Count check: Marwa = odd laps (1, 3, 5, 7) · Safa = even laps (2, 4, 6).")
                .font(.caption)
                .foregroundColor(palette.textSecondary)

            // Silent GPS Control
            Button(action: onToggleGps) {
                HStack(spacing: 6) {
                    Image(systemName: "location.fill")
                    Text(gpsLabel)
                        .font(.subheadline.weight(.medium))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background((isGpsEnabled || isSimulatorRunning) ? palette.primaryContainer : palette.surfaceVariant)
                .foregroundColor((isGpsEnabled || isSimulatorRunning) ? palette.onPrimaryContainer : palette.textPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)

            Divider()
                .overlay(palette.outline.opacity(0.7))

            HStack(spacing: 10) {
                Button(action: onDecrementLap) {
                    Image(systemName: "minus")
                        .font(.headline)
                        .frame(width: 50, height: 50)
                        .foregroundColor(snapshot.completedLaps > 0 ? palette.textPrimary : palette.textSecondary.opacity(0.4))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(palette.outline, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(snapshot.completedLaps == 0)
                .accessibilityLabel("Decrease lap")

                Button(action: onIncrementLap) {
                    HStack(spacing: 6) {
                        if !snapshot.isComplete {
                            Image(systemName: "plus")
                                .font(.headline)
                        }
                        Text(
                            snapshot.isComplete
                                ? "All 7 Laps Complete"
                                : "Reached \(snapshot.direction.toLabel) (Lap \(snapshot.activeLapNumber))"
                        )
                        .font(.body.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(snapshot.isComplete ? palette.surfaceVariant : palette.primary)
                    .foregroundColor(snapshot.isComplete ? palette.textSecondary : palette.onPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(snapshot.isComplete)
                .accessibilityIdentifier("complete_sai_lap_button")
            }

            Button(action: onOpenSupplications) {
                HStack(spacing: 5) {
                    Image(systemName: "book.pages")
                        .font(.caption)
                    Text("Extra Supplications")
                        .font(.caption.weight(.semibold))
                }
                .foregroundColor(palette.primary)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("sai_supplications_button")
        }
        .padding(18)
        .background(palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(palette.outline, lineWidth: 1)
        )
    }
}
