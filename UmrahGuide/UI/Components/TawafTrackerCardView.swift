import SwiftUI

struct TawafTrackerCardView: View {
    let snapshot: TawafTrackerSnapshot
    let yemeniCompass: CompassYemeniSnapshot
    let madhhab: Madhhab
    let gender: PilgrimGender
    let palette: UmrahPalette
    var isStandaloneMode: Bool = false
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

    @State private var showLostCountHelp = false

    private var istilamDone: Int {
        min(snapshot.completedRounds + 1, 8)
    }

    private var paceHint: String {
        if snapshot.isComplete && isStandaloneMode {
            return "All 7 circuits complete! You may pray 2 sunnah rak'ahs near Maqam Ibrahim and drink Zamzam."
        }
        if snapshot.isComplete {
            if gender == .men && madhhab != .maliki {
                return "All 7 rounds done. Cover your right shoulder before praying 2 rak'ahs."
            }
            return "All 7 rounds done. Proceed to pray 2 rak'ahs near Maqam Ibrahim."
        }
        if isStandaloneMode {
            return "Walk anti-clockwise at a calm, steady pace · Keep the Kaaba on your left"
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
        case .simulated: return "Sim Active"
        case .activeMakkah: return "GPS Makkah"
        case .activeLocal: return "GPS Local"
        case .searching: return "GPS Lock…"
        case .weak: return "GPS Weak"
        case .off: return "GPS Off"
        }
    }

    private var compassReadout: String {
        let live: String
        if let deg = yemeniCompass.currentHeadingDeg {
            live = "Compass: \(Int(deg.rounded()))° \(YemeniCornerCompassTracker.cardinalLabel(deg))"
        } else if yemeniCompass.compassAvailable {
            live = "Compass: reading magnetometer…"
        } else {
            live = "Compass sensor unavailable"
        }
        if let target = yemeniCompass.calibratedHeadingDeg {
            return "\(live) · Target: \(Int(target.rounded()))° \(YemeniCornerCompassTracker.cardinalLabel(target))"
        }
        return live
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

            if !snapshot.isComplete && (isGpsEnabled || isSimulatorRunning || yemeniCompass.autoCountRoundsEnabled) {
                let barProgress = (isGpsEnabled || isSimulatorRunning)
                    ? max(snapshot.currentRoundProgress, yemeniCompass.compassRoundProgress)
                    : yemeniCompass.compassRoundProgress
                ProgressView(value: barProgress)
                    .tint(palette.primary)
            }

            Text(paceHint)
                .font(.subheadline)
                .foregroundColor(palette.textSecondary)

            // Magnetometer-driven Yemeni Corner Calibration & Notification Card
            if !snapshot.isComplete {
                let isYemeniNow = yemeniCompass.isYemeniDuaActive
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: yemeniCompass.isCalibrated ? "checkmark.circle.fill" : "safari.fill")
                                .foregroundColor(isYemeniNow ? palette.gold : palette.primary)
                            Text(
                                isYemeniNow
                                    ? "Yemeni Corner — Recite Rabbana atina"
                                    : (yemeniCompass.isCalibrated ? "Yemeni Corner Compass Active" : "Yemeni Corner Compass")
                            )
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(isYemeniNow ? palette.onGoldContainer : palette.textPrimary)
                        }

                        Spacer()

                        if yemeniCompass.isCalibrated || yemeniCompass.pendingCalibration {
                            Button("Reset", action: onClearYemeni)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(palette.primary)
                                .buttonStyle(.plain)
                        }
                    }

                    Text(compassReadout)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(isYemeniNow ? palette.gold : palette.primary)

                    Text(yemeniSubtitle(isYemeniNow: isYemeniNow))
                        .font(.footnote)
                        .foregroundColor(isYemeniNow ? palette.onGoldContainer : palette.textSecondary)

                    if !yemeniCompass.isCalibrated && !yemeniCompass.pendingCalibration {
                        Button(action: onCalibrateYemeni) {
                            HStack(spacing: 6) {
                                Image(systemName: "safari")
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

            // Backup Magnetometer Auto-Round Counter + Optional GPS Bar
            HStack(spacing: 8) {
                Button(action: onToggleCompassRounds) {
                    HStack(spacing: 5) {
                        Image(systemName: "safari.fill")
                            .font(.caption)
                        Text(
                            yemeniCompass.autoCountRoundsEnabled
                                ? "Compass Rounds (\(yemeniCompass.compassSweepDegrees)°)"
                                : "Compass Rounds Off"
                        )
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background(yemeniCompass.autoCountRoundsEnabled ? palette.primaryContainer : palette.surfaceVariant)
                    .foregroundColor(yemeniCompass.autoCountRoundsEnabled ? palette.onPrimaryContainer : palette.textPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("toggle_compass_rounds_button")

                Button(action: onToggleGps) {
                    HStack(spacing: 5) {
                        Image(systemName: "location.fill")
                            .font(.caption)
                        Text(gpsLabel)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background((isGpsEnabled || isSimulatorRunning) ? palette.primaryContainer : palette.surfaceVariant)
                    .foregroundColor((isGpsEnabled || isSimulatorRunning) ? palette.onPrimaryContainer : palette.textPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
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
        if isYemeniNow && yemeniCompass.pendingCalibration {
            return "Recite Rabbana atina above until Round \(snapshot.activeRoundNumber) finishes. Locking magnetometer heading…"
        }
        if isYemeniNow {
            return "Recite Rabbana atina above until you reach Hajar al-Aswad. It clears automatically once Round \(snapshot.activeRoundNumber) completes."
        }
        if yemeniCompass.isCalibrated {
            if yemeniCompass.hasDepartedOppositeSide {
                return "Armed — will vibrate & notify as you turn the Yemeni Corner."
            }
            return "Arms automatically once you pass the opposite side (Hatim) on Round \(snapshot.activeRoundNumber)."
        }
        return "Uses your phone's compass (no GPS needed). On Round 1, tap below as you turn past Rukn al-Yamani to be notified on Rounds 2–7."
    }
}
