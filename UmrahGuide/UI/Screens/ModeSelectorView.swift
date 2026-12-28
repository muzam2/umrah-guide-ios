import SwiftUI

struct ModeSelectorView: View {
    @ObservedObject var store: UmrahStore
    @State private var showSupplicationsSheet = false
    @State private var showSettingsSheet = false

    private var palette: UmrahPalette {
        store.darkMode ? .dark : .light
    }

    private var tawafBadge: String? {
        if store.tawaf.completedRounds >= 1 && store.tawaf.completedRounds <= 6 {
            return "In progress · Round \(store.tawaf.activeRoundNumber) of 7"
        }
        return nil
    }

    private var umrahBadge: String? {
        let inProgress = store.currentStepIndex > 0 || !store.checkedItemIds.isEmpty || store.sai.completedLaps > 0
        return inProgress ? "Resume · Step \(store.currentStep.stepNumber) of \(store.steps.count)" : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                        .font(.title3.weight(.medium))
                        .foregroundColor(palette.gold)
                    Text("Umrah Guide")
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(palette.textPrimary)
                    Text("Choose Tawaf only or the complete guided Umrah workflow.")
                        .font(.subheadline)
                        .foregroundColor(palette.textSecondary)
                }
                .padding(.top, 12)

                modeCard(
                    title: "Tawaf Only",
                    subtitle: "Dedicated 7-circuit Tawaf counter with compass Yemeni Corner alerts, backup magnetometer rounds counter & authentic duas. Ends cleanly once Tawaf is complete.",
                    icon: "safari.fill",
                    chips: ["7 Circuits", "Yemeni Compass", "Ends at Tawaf"],
                    statusBadge: tawafBadge,
                    highlighted: false,
                    identifier: "select_tawaf_only_button"
                ) {
                    store.selectMode(.tawafOnly)
                }

                modeCard(
                    title: "Complete Umrah",
                    subtitle: "Full 12-step checklist & guided workflow from Ihram and Talbiyah through Tawaf, Maqam Ibrahim, Zamzam, Sa'i, and Halq or Taqsir.",
                    icon: "checklist",
                    chips: ["12 Steps", "Tawaf & Sa'i", "Checklist & Duas"],
                    statusBadge: umrahBadge,
                    highlighted: true,
                    identifier: "select_complete_umrah_button"
                ) {
                    store.selectMode(.umrah)
                }

                HStack(spacing: 10) {
                    Button {
                        showSupplicationsSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "book.pages")
                                .font(.subheadline)
                            Text("Supplications")
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .foregroundColor(palette.primary)
                        .background(palette.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(palette.outline, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        showSettingsSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.subheadline)
                            Text("Settings")
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .foregroundColor(palette.primary)
                        .background(palette.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(palette.outline, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)

                Spacer(minLength: 20)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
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

    private func modeCard(
        title: String,
        subtitle: String,
        icon: String,
        chips: [String],
        statusBadge: String?,
        highlighted: Bool,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(highlighted ? palette.primaryContainer : palette.goldContainer)
                                .frame(width: 44, height: 44)
                            Image(systemName: icon)
                                .font(.title3)
                                .foregroundColor(highlighted ? palette.primary : palette.gold)
                        }
                        Text(title)
                            .font(.title3.weight(.semibold))
                            .foregroundColor(palette.textPrimary)
                    }

                    Spacer()

                    Image(systemName: "arrow.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(palette.primary)
                }

                if let statusBadge {
                    Text(statusBadge)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(palette.onGoldContainer)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(palette.goldContainer)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(palette.textSecondary)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 8) {
                    ForEach(chips, id: \.self) { chip in
                        Text(chip)
                            .font(.caption.weight(.medium))
                            .foregroundColor(palette.textSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(palette.surfaceVariant)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(highlighted ? palette.primary.opacity(0.65) : palette.outline, lineWidth: highlighted ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}
