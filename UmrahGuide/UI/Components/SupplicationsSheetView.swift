import SwiftUI

struct SupplicationsSheetView: View {
    let showTransliteration: Bool
    let palette: UmrahPalette
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: SupplicationCategory? = nil

    private var filtered: [SupplicationEntry] {
        guard let selectedCategory else { return ExtraSupplications.all }
        return ExtraSupplications.all.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Authentic duas from Fortress of the Muslim (Hisn al-Muslim) & Qur'an (\(filtered.count))")
                        .font(.footnote)
                        .foregroundColor(palette.textSecondary)
                        .padding(.horizontal, 18)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            categoryChip(title: "All", isSelected: selectedCategory == nil) {
                                selectedCategory = nil
                            }
                            ForEach(SupplicationCategory.allCases) { category in
                                categoryChip(title: category.displayName, isSelected: selectedCategory == category) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 10)

                Divider().overlay(palette.outline.opacity(0.6))

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filtered) { entry in
                            DuaCardView(
                                dua: entry.dua,
                                palette: palette,
                                showTransliteration: showTransliteration,
                                badgeText: entry.category.displayName
                            )
                        }
                    }
                    .padding(18)
                }
            }
            .background(palette.background.ignoresSafeArea())
            .navigationTitle("Supplications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(palette.primary)
                        .accessibilityIdentifier("close_supplications_button")
                }
            }
        }
    }

    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? palette.primary : palette.surface)
            .foregroundColor(isSelected ? palette.onPrimary : palette.textPrimary)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? palette.primary : palette.outline, lineWidth: 1)
            )
            .buttonStyle(.plain)
    }
}
