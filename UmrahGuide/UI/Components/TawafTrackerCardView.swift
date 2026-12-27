import SwiftUI

struct TawafTrackerCardView: View {
    let snapshot: TawafTrackerSnapshot
    let madhhab: Madhhab
    let gender: PilgrimGender
    let palette: UmrahPalette
    let isGpsEnabled: Bool
    let isSimulatorRunning: Bool
    let onToggleGps: () -> Void
    let onIncrementRound: () -> Void
    let onDecrementRound: () -> Void
    let onCalibrateYemeni: () -> Void
    let onAtYemeniThisRound: () -> Void
    let onClearYemeni: () -> Void
    let onMarkStartLine: () -> Void
    let onOpenSupplications: () -> Void

    @State private var showLostCountHelp = false

    private var istilamDone: Int {
        min(snapshot.completedRounds + 1, 8)
    }

    private var paceHint: String {
        if snapshot.isComplete {
            if gender == .men && madhhab != .maliki {
                return "All 7 rounds done. Cover your right shoulder before praying 2 rak'ahs."
            }
            return "All 7 rounds done. Proceed to pray 2 rak'ahs near Maqam Ibrahim."
        }
        if gender == .men && snapshot.activeRoundNumber <= 3 {
            if madhhab == .maliki {
                return "Rounds 1–3: Raml (brisk pace if space allows) · Keep both shoulders covered (Maliki)"
            }
            return "Rounds 1–3: Raml (brisk pace if space allows) · Right shoulder uncovered (Idtiba)"
        }
        if gender == .men {
            if madhhab == .maliki {
                return "Rounds 4–7: Walk at a normal pace"
            }
            return "Rounds 4–7: Walk at a normal pace · Keep right shoulder uncovered until Tawaf ends"
        }
        return "Walk at a calm, normal pace · Keep the Kaaba on your left"
    }

    private var gpsLabel: String {
        switch snapshot.signalQuality {
        case .simulated: return "GPS Simulator Active"
        case .activeMakkah: return "GPS Tracking · Makkah"
        case .activeLocal: return "GPS Tracking · Local"
        case .searching: return "GPS Locking…"
        case .weak: return "GPS Weak · Use Buttons"
        case .off: return "Enable GPS Tracking"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header row
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(snapshot.isComplete ? "TAWAF COMPLETE" : "CURRENT CIRCUIT")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(palette.primary)
                        .tracking(0.5)
                    Text(snapshot.isComplete ? "7 of 7 Done" : "Round \(snapshot.activeRoundNumber) of 7")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(palette.textPrimary)
                        .accessibilityIdentifier("tawaf_round_title")
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Completed: \(snapshot.completedRounds)/7")
                        .font(.caption.weight(.medium))
                        .foregroundColor(palette.textPrimary)
                    Text("Istilam: \(istilamDone) of 8")
                        .font(.caption)
                        .foregroundColor(palette.textSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(palette.surfaceVariant)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            // 7-segment round indicator
            HStack(spacing: 6) {
                ForEach(1...7, id: \.self) { round in
                    let isDone = round <= snapshot.completedRounds
                    let isCurrent = !snapshot.isComplete && round == snapshot.activeRoundNumber
                    Capsule()
                        .fill(isDone ? palette.primary : (isCurrent ? palette.gold : palette.surfaceVariant))
                        .frame(height: 8)
                }
            }

            if !snapshot.isComplete && (isGpsEnabled || isSimulatorRunning) {
                ProgressView(value: snapshot.currentRoundProgress)
                    .tint(palette.primary)
            }

            Text(paceHint)
                .font(.subheadline)
                .foregroundColor(palette.textSecondary)

            // Silent GPS Tracking Controls
            HStack(spacing: 8) {
                Button(action: onToggleGps) {
                    HStack(spacing: 6) {
                        Image(systemName: "location.fill")
                            .font(.subheadline)
                        Text(gpsLabel)
                            .font(.subheadline.weight(.medium))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background((isGpsEnabled || isSimulatorRunning) ? palette.primaryContainer : palette.surfaceVariant)
                    .foregroundColor((isGpsEnabled || isSimulatorRunning) ? palette.onPrimaryContainer : palette.textPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                if (isGpsEnabled || isSimulatorRunning) && !snapshot.isComplete {
                    Button(action: onMarkStartLine) {
                        Text("Mark Start")
                            .font(.subheadline.weight(.medium))
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .foregroundColor(palette.primary)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(palette.outline, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Yemeni Corner Calibration & Subsequent-Round Reminder Block
            if !snapshot.isComplete {
                let isYemeniNow = snapshot.isYemeniDuaActive
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: snapshot.calibratedYemeniCorner != nil ? "checkmark.circle.fill" : "mappin.circle.fill")
                                .foregroundColor(isYemeniNow ? palette.gold : palette.primary)
                            Text(
                                isYemeniNow
                                    ? "Yemeni Corner — Recite Rabbana atina"
                                    : (snapshot.calibratedYemeniCorner != nil ? "Yemeni Corner Calibrated" : "Yemeni Corner Calibration")
                            )
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(isYemeniNow ? palette.onGoldContainer : palette.textPrimary)
                        }

                        Spacer()

                        if snapshot.calibratedYemeniCorner != nil || snapshot.pendingYemeniCalibration {
                            Button("Reset", action: onClearYemeni)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(palette.primary)
                                .buttonStyle(.plain)
                        }
                    }

                    Text(yemeniSubtitle(isYemeniNow: isYemeniNow))
                        .font(.footnote)
                        .foregroundColor(isYemeniNow ? palette.onGoldContainer : palette.textSecondary)

                    if snapshot.calibratedYemeniCorner == nil && !snapshot.pendingYemeniCalibration {
                        Button(action: onCalibrateYemeni) {
                            HStack(spacing: 6) {
                                Image(systemName: "mappin.and.ellipse")
                                Text("Mark Yemeni Corner")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 14)
                            .foregroundColor(palette.primary)
                            .background(palette.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(palette.primary.opacity(0.4), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("mark_yemeni_corner_button")
                    } else if !isYemeniNow {
                        Button(action: onAtYemeniThisRound) {
                            HStack(spacing: 6) {
                                Image(systemName: "mappin.circle")
                                Text("At Yemeni Corner Now")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 14)
                            .foregroundColor(palette.primary)
                            .background(palette.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(palette.outline, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("at_yemeni_corner_now_button")
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(isYemeniNow ? palette.goldContainer : palette.surfaceVariant.opacity(0.75))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isYemeniNow ? palette.gold : Color.clear, lineWidth: 1.5)
                )
            }

            Divider()
                .overlay(palette.outline.opacity(0.7))

            // Primary quiet button controls
            HStack(spacing: 10) {
                Button(action: onDecrementRound) {
                    Image(systemName: "minus")
                        .font(.headline)
                        .frame(width: 50, height: 50)
                        .foregroundColor(snapshot.completedRounds > 0 ? palette.textPrimary : palette.textSecondary.opacity(0.4))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(palette.outline, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(snapshot.completedRounds == 0)
                .accessibilityLabel("Decrease round")

                Button(action: onIncrementRound) {
                    HStack(spacing: 6) {
                        if !snapshot.isComplete {
                            Image(systemName: "plus")
                                .font(.headline)
                        }
                        Text(snapshot.isComplete ? "All 7 Circuits Complete" : "Complete Round \(snapshot.activeRoundNumber)")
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
                .accessibilityIdentifier("complete_tawaf_round_button")
            }

            // Extra Supplications & Lost count helper row
            HStack {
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
                .accessibilityIdentifier("tawaf_supplications_button")

                Spacer()

                Button(showLostCountHelp ? "Hide lost-count rule" : "Lost count?") {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showLostCountHelp.toggle()
                    }
                }
                .font(.caption.weight(.semibold))
                .foregroundColor(palette.primary)
                .buttonStyle(.plain)
            }

            if showLostCountHelp {
                Text("If unsure (e.g. 3 or 4), check with a companion first. Otherwise take the lower number you are certain of and complete the remaining circuits. Doubts that occur after finishing all 7 are ignored.")
                    .font(.footnote)
                    .foregroundColor(palette.textSecondary)
            }
        }
        .padding(18)
        .background(palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(palette.outline, lineWidth: 1)
        )
    }

    private func yemeniSubtitle(isYemeniNow: Bool) -> String {
        if isYemeniNow && snapshot.pendingYemeniCalibration {
            return "Recite Rabbana atina (below) until you complete Round \(snapshot.activeRoundNumber). Waiting for GPS lock to save coordinates for Rounds 2–7."
        }
        if isYemeniNow {
            return "Recite Rabbana atina (below) until you reach Hajar al-Aswad. It will clear automatically once Round \(snapshot.activeRoundNumber) is completed."
        }
        if let cal = snapshot.calibratedYemeniCorner {
            let distStr = snapshot.distanceToYemeniMeters.map { " · \(Int($0.rounded())) m away" } ?? ""
            return "Saved on Round \(cal.calibratedAtRound)\(distStr). You'll be reminded automatically when approaching on Round \(snapshot.activeRoundNumber)."
        }
        return "On Round 1, tap below when you reach Rukn al-Yamani to save its location and be reminded on Rounds 2–7."
    }
}
