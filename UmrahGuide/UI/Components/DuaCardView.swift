import SwiftUI

struct DuaCardView: View {
    let dua: DuaItem
    let palette: UmrahPalette
    let showTransliteration: Bool
    var highlighted: Bool = false
    var badgeText: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let badgeText {
                Text(badgeText.uppercased())
                    .font(.caption.weight(.bold))
                    .foregroundColor(palette.gold)
                    .tracking(0.5)
            }

            Text(dua.title)
                .font(.headline)
                .foregroundColor(highlighted ? palette.onGoldContainer : palette.textPrimary)

            if let context = dua.contextNote, !context.isEmpty {
                Text(context)
                    .font(.subheadline)
                    .foregroundColor(palette.textSecondary)
            }

            Text(dua.arabic)
                .font(.system(size: 24, weight: .regular))
                .lineSpacing(10)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .environment(\.layoutDirection, .rightToLeft)
                .foregroundColor(palette.textPrimary)
                .padding(.vertical, 6)

            Divider()
                .overlay(palette.outline.opacity(0.7))

            if showTransliteration {
                Text(dua.transliteration)
                    .font(.subheadline.italic())
                    .foregroundColor(palette.primary)
            }

            Text(dua.translation)
                .font(.subheadline)
                .foregroundColor(palette.textPrimary)

            if let repeatHint = dua.repeatHint, !repeatHint.isEmpty {
                Text(repeatHint)
                    .font(.caption.weight(.medium))
                    .foregroundColor(palette.gold)
            }

            if let source = dua.source, !source.isEmpty {
                Text(source)
                    .font(.caption)
                    .foregroundColor(palette.textSecondary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(highlighted ? palette.goldContainer : palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(highlighted ? palette.gold : palette.outline, lineWidth: highlighted ? 1.5 : 1)
        )
    }
}
