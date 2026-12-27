import SwiftUI

struct GuideAndSettingsSheetView: View {
    @ObservedObject var store: UmrahStore
    let palette: UmrahPalette
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $selectedTab) {
                    Text("Settings").tag(0)
                    Text("Ihram Rules").tag(1)
                    Text("FAQs").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if selectedTab == 0 {
                            settingsContent
                        } else if selectedTab == 1 {
                            ihramRulesContent
                        } else {
                            faqsContent
                        }
                    }
                    .padding(18)
                }
            }
            .background(palette.background.ignoresSafeArea())
            .navigationTitle("Guide & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(palette.primary)
                }
            }
        }
    }

    private var settingsContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("School of Fiqh (Madhhab)")
                    .font(.headline)
                    .foregroundColor(palette.textPrimary)

                HStack(spacing: 8) {
                    ForEach(Madhhab.allCases) { m in
                        let selected = store.madhhab == m
                        Button(m.displayName) {
                            store.setMadhhab(m)
                        }
                        .font(.caption.weight(.semibold))
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(selected ? palette.primary : palette.surface)
                        .foregroundColor(selected ? palette.onPrimary : palette.textPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(selected ? palette.primary : palette.outline, lineWidth: 1)
                        )
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Guidance Profile")
                    .font(.headline)
                    .foregroundColor(palette.textPrimary)

                HStack(spacing: 8) {
                    ForEach(PilgrimGender.allCases) { g in
                        let selected = store.gender == g
                        Button(g.displayName) {
                            store.setGender(g)
                        }
                        .font(.subheadline.weight(.semibold))
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(selected ? palette.primary : palette.surface)
                        .foregroundColor(selected ? palette.onPrimary : palette.textPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(selected ? palette.primary : palette.outline, lineWidth: 1)
                        )
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(spacing: 12) {
                Toggle(isOn: Binding(get: { store.darkMode }, set: { store.setDarkMode($0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Night Mode (Low Glare)").font(.subheadline.weight(.semibold)).foregroundColor(palette.textPrimary)
                        Text("Gentle dark theme for night Umrah").font(.caption).foregroundColor(palette.textSecondary)
                    }
                }
                .tint(palette.primary)

                Divider().overlay(palette.outline)

                Toggle(isOn: Binding(get: { store.showTransliteration }, set: { store.setShowTransliteration($0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Show Transliteration").font(.subheadline.weight(.semibold)).foregroundColor(palette.textPrimary)
                        Text("Display phonetic Latin reading under Arabic duas").font(.caption).foregroundColor(palette.textSecondary)
                    }
                }
                .tint(palette.primary)

                Divider().overlay(palette.outline)

                Toggle(isOn: Binding(get: { store.keepScreenOn }, set: { store.setKeepScreenOn($0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Keep Screen Awake").font(.subheadline.weight(.semibold)).foregroundColor(palette.textPrimary)
                        Text("Prevents screen timeout during Tawaf & Sa'i").font(.caption).foregroundColor(palette.textSecondary)
                    }
                }
                .tint(palette.primary)
            }
            .padding(14)
            .background(palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(palette.outline, lineWidth: 1))

            VStack(alignment: .leading, spacing: 8) {
                Text("Practice & Testing")
                    .font(.headline)
                    .foregroundColor(palette.textPrimary)
                Text("Simulates walking anti-clockwise around the Kaaba (or between Safa & Marwa) so you can preview automatic GPS counting and Yemeni Corner calibration anywhere.")
                    .font(.footnote)
                    .foregroundColor(palette.textSecondary)

                Button {
                    store.toggleSimulator()
                    dismiss()
                } label: {
                    Text(store.isSimulatorRunning ? "Stop GPS Walk Simulator" : "Start GPS Walk Simulator")
                        .font(.subheadline.weight(.semibold))
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .foregroundColor(palette.primary)
                        .background(palette.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(palette.outline, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.surfaceVariant)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Button {
                store.resetUmrah()
                dismiss()
            } label: {
                Text("Start Fresh Umrah (Reset Progress)")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundColor(palette.primary)
                    .background(palette.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(palette.outline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("reset_umrah_button")
        }
    }

    private var ihramRulesContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Prohibitions While in Ihram")
                .font(.headline)
                .foregroundColor(palette.textPrimary)
            Text("These restrictions apply from entering Ihram at the Miqat until Halq or Taqsir is completed.")
                .font(.subheadline)
                .foregroundColor(palette.textSecondary)

            ForEach(Array(UmrahGuideContent.ihramRestrictions.enumerated()), id: \.offset) { _, item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(palette.textPrimary)
                    Text(item.detail)
                        .font(.footnote)
                        .foregroundColor(palette.textSecondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(palette.outline, lineWidth: 1))
            }
        }
    }

    private var faqsContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Reference FAQs")
                .font(.headline)
                .foregroundColor(palette.textPrimary)

            ForEach(Array(UmrahGuideContent.quickFaqs.enumerated()), id: \.offset) { _, faq in
                VStack(alignment: .leading, spacing: 4) {
                    Text(faq.question)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(palette.textPrimary)
                    Text(faq.answer)
                        .font(.footnote)
                        .foregroundColor(palette.textSecondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(palette.outline, lineWidth: 1))
            }
        }
    }
}
