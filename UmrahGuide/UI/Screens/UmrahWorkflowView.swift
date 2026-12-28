import SwiftUI

struct UmrahWorkflowView: View {
    @ObservedObject var store: UmrahStore
    @State private var showChecklistSheet = false
    @State private var showSupplicationsSheet = false
    @State private var showSettingsSheet = false
    @State private var notesExpanded = false

    private var palette: UmrahPalette {
        store.darkMode ? .dark : .light
    }

    private var step: UmrahStep {
        store.currentStep
    }

    var body: some View {
        VStack(spacing: 0) {
            topHeader

            // Progress hairline
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(palette.surfaceVariant)
                    Rectangle()
                        .fill(palette.primary)
                        .frame(width: geo.size.width * store.overallProgress)
                        .animation(.easeInOut(duration: 0.25), value: store.overallProgress)
                }
            }
            .frame(height: 3)

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Color.clear.frame(height: 0).id("top_anchor")

                        if let banner = store.activeBannerMessage, !banner.isEmpty {
                            bannerView(message: banner, isYemeni: store.isYemeniBannerHighlighted)
                        }

                        // Step title & summary
                        VStack(alignment: .leading, spacing: 6) {
                            Text(step.title)
                                .font(.title2.weight(.semibold))
                                .foregroundColor(palette.textPrimary)
                            Text(step.summary)
                                .font(.subheadline)
                                .foregroundColor(palette.textSecondary)
                        }

                        // Surface Rabbana atina immediately at the top while at the Yemeni Corner
                        // with a quick one-tap Complete Round button so the pilgrim never needs to scroll.
                        if step.stepType == .tawafCounter && store.yemeniCompass.isYemeniDuaActive,
                           let yemeniDua = step.duas.first(where: { $0.id == "dua_yemeni_corner" }) {
                            VStack(spacing: 10) {
                                DuaCardView(
                                    dua: yemeniDua,
                                    palette: palette,
                                    showTransliteration: store.showTransliteration,
                                    highlighted: true,
                                    badgeText: "Recite Until Black Stone · Yemeni Corner"
                                )
                                Button {
                                    store.incrementTawafRound()
                                } label: {
                                    Text("Reached Black Stone · Complete Round \(store.tawaf.activeRoundNumber)")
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

                        // Counter card for Tawaf or Sa'i
                        switch step.stepType {
                        case .tawafCounter:
                            TawafTrackerCardView(
                                snapshot: store.tawaf,
                                yemeniCompass: store.yemeniCompass,
                                madhhab: store.madhhab,
                                gender: store.gender,
                                palette: palette,
                                isGpsEnabled: store.isGpsTrackingEnabled,
                                isSimulatorRunning: store.isSimulatorRunning,
                                onToggleGps: { store.toggleGpsTracking() },
                                onToggleCompassRounds: { store.toggleCompassAutoRoundCounter() },
                                onIncrementRound: { store.incrementTawafRound() },
                                onDecrementRound: { store.decrementTawafRound() },
                                onCalibrateYemeni: { store.calibrateYemeniCorner() },
                                onAtYemeniThisRound: { store.markAtYemeniCornerThisRound() },
                                onClearYemeni: { store.clearYemeniCalibration() },
                                onOpenSupplications: { showSupplicationsSheet = true }
                            )
                        case .saiCounter:
                            SaiTrackerCardView(
                                snapshot: store.sai,
                                gender: store.gender,
                                palette: palette,
                                isGpsEnabled: store.isGpsTrackingEnabled,
                                isSimulatorRunning: store.isSimulatorRunning,
                                onToggleGps: { store.toggleGpsTracking() },
                                onIncrementLap: { store.incrementSaiLap() },
                                onDecrementLap: { store.decrementSaiLap() },
                                onOpenSupplications: { showSupplicationsSheet = true }
                            )
                        case .standard:
                            EmptyView()
                        }

                        // Context-Aware Duas (on Tawaf, dua_yemeni_corner is shown above the counter when active)
                        ForEach(visibleDuas) { dua in
                            DuaCardView(
                                dua: dua,
                                palette: palette,
                                showTransliteration: store.showTransliteration
                            )
                        }

                        // Step Mini-Checklist
                        if !step.checklist.isEmpty {
                            stepChecklistCard
                        }

                        // Madhhab-tailored note
                        if let note = step.madhhabNote(store.madhhab, store.gender), !note.isEmpty {
                            Text(note)
                                .font(.footnote)
                                .foregroundColor(palette.textSecondary)
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(palette.surfaceVariant)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        // Collapsible Guidance & Details
                        if !step.guidanceNotes.isEmpty {
                            guidanceNotesCard
                        }

                        Spacer(minLength: 16)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                }
                .onChange(of: step.id) { _, _ in
                    notesExpanded = false
                    withAnimation {
                        proxy.scrollTo("top_anchor", anchor: .top)
                    }
                }
            }

            bottomActionBar
        }
        .background(palette.background.ignoresSafeArea())
        .onAppear {
            if ProcessInfo.processInfo.environment["UMRAH_DEMO_SUPPLICATIONS"] == "1" {
                showSupplicationsSheet = true
            }
        }
        .sheet(isPresented: $showSupplicationsSheet) {
            SupplicationsSheetView(
                showTransliteration: store.showTransliteration,
                palette: palette
            )
            .preferredColorScheme(store.darkMode ? .dark : .light)
        }
        .sheet(isPresented: $showChecklistSheet) {
            ChecklistSheetView(
                steps: store.steps,
                currentStepIndex: store.currentStepIndex,
                checkedItemIds: store.checkedItemIds,
                tawafRounds: store.tawaf.completedRounds,
                saiLaps: store.sai.completedLaps,
                palette: palette,
                onSelectStep: { store.goToStep($0) }
            )
            .preferredColorScheme(store.darkMode ? .dark : .light)
        }
        .sheet(isPresented: $showSettingsSheet) {
            GuideAndSettingsSheetView(store: store, palette: palette)
                .preferredColorScheme(store.darkMode ? .dark : .light)
        }
    }

    private var visibleDuas: [DuaItem] {
        guard step.stepType == .tawafCounter else { return step.duas }
        return step.duas.filter { $0.id != "dua_yemeni_corner" }
    }

    private var topHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(step.phase.displayName.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundColor(palette.primary)
                    .tracking(0.5)
                Text("Step \(step.stepNumber) of \(store.steps.count)")
                    .font(.headline)
                    .foregroundColor(palette.textPrimary)
                    .accessibilityIdentifier("step_counter_label")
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
                .accessibilityIdentifier("open_supplications_button")

                Button {
                    showChecklistSheet = true
                } label: {
                    Image(systemName: "checklist")
                        .font(.title3)
                        .foregroundColor(palette.textPrimary)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Full Umrah Checklist")
                .accessibilityIdentifier("open_checklist_button")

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
                .accessibilityIdentifier("open_settings_button")
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(palette.background)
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

    private var stepChecklistCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("CHECKLIST FOR THIS STEP")
                .font(.caption.weight(.semibold))
                .foregroundColor(palette.primary)
                .tracking(0.5)
                .padding(.bottom, 4)

            ForEach(Array(step.checklist.enumerated()), id: \.element.id) { idx, item in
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

                if idx < step.checklist.count - 1 {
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

    private var guidanceNotesCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    notesExpanded.toggle()
                }
            } label: {
                HStack {
                    Text("Guidance & Notes (\(step.guidanceNotes.count))")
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
                    ForEach(Array(step.guidanceNotes.enumerated()), id: \.offset) { _, note in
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

    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Divider().overlay(palette.outline)
            HStack(spacing: 10) {
                if !store.isFirstStep {
                    Button {
                        store.goToPreviousStep()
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
                    .accessibilityLabel("Previous step")
                }

                Button {
                    if store.nextStep != nil {
                        store.goToNextStep()
                    } else {
                        store.resetUmrah()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(store.nextStep.map { "Next: \($0.shortTitle)" } ?? "Umrah Complete · Start New")
                            .font(.body.weight(.semibold))
                        if store.nextStep != nil {
                            Image(systemName: "arrow.right")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(palette.primary)
                    .foregroundColor(palette.onPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("next_step_button")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(palette.surface)
        }
    }
}
