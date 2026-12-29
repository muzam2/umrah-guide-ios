import SwiftUI

/// Standalone Tawaf Only 2-step screen:
/// - Step 1 of 2: Prepare & Begin Tawaf (Wudu, Black Stone alignment, Tawaf Niyyah, 1st Istilam)
/// - Step 2 of 2: Tawaf (7 Circuits) embedding the reusable `TawafModuleView`
/// Ends cleanly once all 7 circuits are complete (does not advance to Sa'i or Halq/Taqsir).
struct TawafOnlyView: View {
    @ObservedObject var store: UmrahStore
    @State private var showSupplicationsSheet = false
    @State private var showSettingsSheet = false
    @State private var notesExpanded = false

    private var palette: UmrahPalette {
        store.darkMode ? .dark : .light
    }

    private var isPrepStep: Bool {
        store.tawafOnlyStepIndex == 0
    }

    private var prepStep: UmrahStep {
        store.tawafPrepStep
    }

    private var tawafStep: UmrahStep {
        store.tawafStep
    }

    private var activeStep: UmrahStep {
        isPrepStep ? prepStep : tawafStep
    }

    private var tawafProgress: Double {
        if isPrepStep { return 1.0 / 8.0 }
        return max(0.0, min(1.0, Double(1 + store.tawaf.completedRounds) / 8.0))
    }

    private var standalonePrepChecklist: [ChecklistItem] {
        prepStep.checklist.filter { $0.id != "tprep_idtiba" && $0.id != "tprep_stop_talbiyah" }
    }

    var body: some View {
        VStack(spacing: 0) {
            topHeader

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(palette.surfaceVariant)
                    Rectangle()
                        .fill(palette.primary)
                        .frame(width: geo.size.width * tawafProgress)
                        .animation(.easeInOut(duration: 0.25), value: tawafProgress)
                }
            }
            .frame(height: 3)

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Color.clear.frame(height: 0).id("tawaf_only_top")

                        if let banner = store.activeBannerMessage, !banner.isEmpty {
                            bannerView(message: banner, isYemeni: store.isYemeniBannerHighlighted)
                        }

                        if isPrepStep {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(prepStep.title)
                                    .font(.title2.weight(.semibold))
                                    .foregroundColor(palette.textPrimary)
                                Text(prepStep.summary)
                                    .font(.subheadline)
                                    .foregroundColor(palette.textSecondary)
                            }

                            ForEach(prepStep.duas) { dua in
                                DuaCardView(
                                    dua: dua,
                                    palette: palette,
                                    showTransliteration: store.showTransliteration
                                )
                            }

                            if !standalonePrepChecklist.isEmpty {
                                prepChecklistCard
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Tawaf (7 Circuits)")
                                    .font(.title2.weight(.semibold))
                                    .foregroundColor(palette.textPrimary)
                                Text("Walk 7 anti-clockwise circuits keeping the Kaaba on your left. Calibrate the Yemeni Corner on Round 1 for compass alerts on Rounds 2–7.")
                                    .font(.subheadline)
                                    .foregroundColor(palette.textSecondary)
                            }

                            TawafModuleView(
                                snapshot: store.tawaf,
                                yemeniCompass: store.yemeniCompass,
                                yemeniDua: tawafStep.duas.first(where: { $0.id == "dua_yemeni_corner" }),
                                madhhab: store.madhhab,
                                gender: store.gender,
                                palette: palette,
                                showTransliteration: store.showTransliteration,
                                isStandaloneMode: true,
                                isGpsEnabled: store.isGpsTrackingEnabled,
                                isSimulatorRunning: store.isSimulatorRunning,
                                onToggleGps: { store.toggleGpsTracking() },
                                onToggleCompassRounds: { store.toggleCompassAutoRoundCounter() },
                                onIncrementRound: { store.incrementTawafRound() },
                                onDecrementRound: { store.decrementTawafRound() },
                                onCalibrateYemeni: { store.calibrateYemeniCorner() },
                                onAtYemeniThisRound: { store.markAtYemeniCornerThisRound() },
                                onClearYemeni: { store.clearYemeniCalibration() },
                                onOpenSupplications: { showSupplicationsSheet = true },
                                onResetStandaloneTawaf: { store.resetTawafOnly() },
                                onFinishStandaloneTawaf: { store.finishTawafOnlyAndReturnHome() }
                            )

                            ForEach(tawafStep.duas.filter { $0.id != "dua_yemeni_corner" }) { dua in
                                DuaCardView(
                                    dua: dua,
                                    palette: palette,
                                    showTransliteration: store.showTransliteration
                                )
                            }
                        }

                        if let note = activeStep.madhhabNote(store.madhhab, store.gender), !note.isEmpty {
                            Text(note)
                                .font(.footnote)
                                .foregroundColor(palette.textSecondary)
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(palette.surfaceVariant)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        if !activeStep.guidanceNotes.isEmpty {
                            guidanceNotesCard
                        }

                        Spacer(minLength: 16)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                }
                .onChange(of: store.tawafOnlyStepIndex) { _, _ in
                    notesExpanded = false
                    withAnimation {
                        proxy.scrollTo("tawaf_only_top", anchor: .top)
                    }
                }
            }

            bottomBar
        }
        .background(palette.background.ignoresSafeArea())
        .sheet(isPresented: $showSupplicationsSheet) {
            SupplicationsSheetView(
                showTransliteration: store.showTransliteration,
                palette: palette
            )
            .preferredColorScheme(store.darkMode ? .dark : .light)
        }
        .sheet(isPresented: $showSettingsSheet) {
            GuideAndSettingsSheetView(store: store, palette: palette)
                .preferredColorScheme(store.darkMode ? .dark : .light)
        }
    }

    private var topHeader: some View {
        HStack {
            Button {
                store.returnToModeSelector()
            } label: {
                Image(systemName: "house")
                    .font(.headline)
                    .foregroundColor(palette.textPrimary)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to Mode Selector")
            .accessibilityIdentifier("back_to_modes_button")

            VStack(alignment: .leading, spacing: 2) {
                Text("TAWAF ONLY")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(palette.primary)
                    .tracking(0.5)
                Text(
                    isPrepStep
                        ? "Step 1 of 2 · Prepare & Begin"
                        : (store.tawaf.isComplete ? "Step 2 of 2 · Tawaf Complete" : "Step 2 of 2 · 7 Circuits")
                )
                .font(.headline)
                .foregroundColor(palette.textPrimary)
            }

            Spacer()

            HStack(spacing: 4) {
                Button {
                    showSupplicationsSheet = true
                } label: {
                    Image(systemName: "book.pages")
                        .font(.title3)
                        .foregroundColor(palette.textPrimary)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Supplications")

                Button {
                    showSettingsSheet = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.title3)
                        .foregroundColor(palette.textPrimary)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Guide Settings & Reference")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(palette.background)
    }

    private var prepChecklistCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("CHECKLIST BEFORE STARTING")
                .font(.caption.weight(.semibold))
                .foregroundColor(palette.primary)
                .tracking(0.5)
                .padding(.bottom, 4)

            ForEach(Array(standalonePrepChecklist.enumerated()), id: \.element.id) { idx, item in
                let checked = store.checkedItemIds.contains(item.id)
                Button {
                    store.toggleChecklistItem(item.id)
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: checked ? "checkmark.square.fill" : "square")
                            .font(.title3)
                            .foregroundColor(checked ? palette.primary : palette.textSecondary)
                            .padding(.top, 1)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.text)
                                .font(.subheadline)
                                .strikethrough(checked)
                                .foregroundColor(checked ? palette.textSecondary : palette.textPrimary)
                                .multilineTextAlignment(.leading)

                            if let sub = item.subtitle, !sub.isEmpty {
                                Text(sub)
                                    .font(.caption)
                                    .foregroundColor(palette.textSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)

                if idx < standalonePrepChecklist.count - 1 {
                    Divider()
                        .overlay(palette.outline.opacity(0.5))
                        .padding(.leading, 32)
                }
            }
        }
        .padding(16)
        .background(palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.outline, lineWidth: 1)
        )
    }

    private func bannerView(message: String, isYemeni: Bool) -> some View {
        HStack(spacing: 10) {
            Text(message)
                .font(.footnote.weight(.medium))
                .foregroundColor(isYemeni ? palette.onGoldContainer : palette.onPrimaryContainer)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                store.dismissBanner()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundColor(isYemeni ? palette.onGoldContainer : palette.onPrimaryContainer)
                    .frame(width: 26, height: 26)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(isYemeni ? palette.goldContainer : palette.primaryContainer)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isYemeni ? palette.gold : palette.primary, lineWidth: 1)
        )
    }

    private var guidanceNotesCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    notesExpanded.toggle()
                }
            } label: {
                HStack {
                    Text("Guidance & Notes (\(activeStep.guidanceNotes.count))")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(palette.textPrimary)
                    Spacer()
                    Image(systemName: notesExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(palette.textSecondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if notesExpanded {
                Divider().overlay(palette.outline.opacity(0.6))
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(activeStep.guidanceNotes.enumerated()), id: \.offset) { _, note in
                        Text("• \(note)")
                            .font(.footnote)
                            .foregroundColor(palette.textSecondary)
                    }
                }
                .padding(16)
            }
        }
        .background(palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(palette.outline, lineWidth: 1)
        )
    }

    private var bottomBar: some View {
        VStack(spacing: 0) {
            Divider().overlay(palette.outline)
            HStack(spacing: 10) {
                if isPrepStep {
                    Button {
                        store.returnToModeSelector()
                    } label: {
                        Text("Modes")
                            .font(.body.weight(.semibold))
                            .padding(.horizontal, 16)
                            .frame(height: 50)
                            .foregroundColor(palette.textPrimary)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(palette.outline, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)

                    Button {
                        store.setTawafOnlyStep(1)
                    } label: {
                        HStack(spacing: 6) {
                            Text("Next: Tawaf (7 Rounds)")
                                .font(.body.weight(.semibold))
                            Image(systemName: "arrow.right")
                                .font(.subheadline.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(palette.primary)
                        .foregroundColor(palette.onPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("tawaf_only_next_rounds_button")
                } else if store.tawaf.isComplete {
                    Button {
                        store.resetTawafOnly()
                    } label: {
                        Text("New Tawaf")
                            .font(.body.weight(.semibold))
                            .padding(.horizontal, 16)
                            .frame(height: 50)
                            .foregroundColor(palette.primary)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(palette.outline, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)

                    Button {
                        store.finishTawafOnlyAndReturnHome()
                    } label: {
                        Text("Tawaf Complete · Done")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(palette.primary)
                            .foregroundColor(palette.onPrimary)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("finish_tawaf_only_button")
                } else {
                    Button {
                        store.setTawafOnlyStep(0)
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.headline)
                            .frame(width: 50, height: 50)
                            .foregroundColor(palette.textPrimary)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(palette.outline, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back to Prepare & Begin Tawaf")

                    Button {
                        showSupplicationsSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "book.pages")
                                .font(.subheadline)
                            Text("Extra Supplications")
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(palette.primary)
                        .foregroundColor(palette.onPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(palette.surface)
        }
    }
}
