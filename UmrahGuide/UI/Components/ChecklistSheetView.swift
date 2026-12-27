import SwiftUI

struct ChecklistSheetView: View {
    let steps: [UmrahStep]
    let currentStepIndex: Int
    let checkedItemIds: Set<String>
    let tawafRounds: Int
    let saiLaps: Int
    let palette: UmrahPalette
    let onSelectStep: (Int) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Tap any step to jump directly to it.")
                        .font(.subheadline)
                        .foregroundColor(palette.textSecondary)
                        .padding(.bottom, 4)

                    ForEach(Array(steps.enumerated()), id: \.element.id) { idx, step in
                        let isCurrent = idx == currentStepIndex
                        let doneItems = step.checklist.filter { checkedItemIds.contains($0.id) }.count
                        let allDone = !step.checklist.isEmpty && doneItems == step.checklist.count

                        Button {
                            onSelectStep(idx)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: (allDone || idx < currentStepIndex)
                                      ? "checkmark.circle.fill"
                                      : (isCurrent ? "smallcircle.filled.circle" : "circle"))
                                    .font(.title3)
                                    .foregroundColor((allDone || idx <= currentStepIndex) ? palette.primary : palette.textSecondary)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(step.stepNumber). \(step.title)")
                                        .font(.subheadline.weight(isCurrent ? .bold : .semibold))
                                        .foregroundColor(isCurrent ? palette.onPrimaryContainer : palette.textPrimary)
                                        .multilineTextAlignment(.leading)

                                    Text(stepSubtitle(step: step, doneItems: doneItems))
                                        .font(.caption)
                                        .foregroundColor(isCurrent ? palette.onPrimaryContainer.opacity(0.8) : palette.textSecondary)
                                }

                                Spacer()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(isCurrent ? palette.primaryContainer : palette.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(palette.outline.opacity(isCurrent ? 0 : 0.7), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("checklist_step_\(step.stepNumber)")
                    }
                }
                .padding(18)
            }
            .background(palette.background.ignoresSafeArea())
            .navigationTitle("Umrah Checklist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(palette.primary)
                }
            }
        }
    }

    private func stepSubtitle(step: UmrahStep, doneItems: Int) -> String {
        switch step.stepType {
        case .tawafCounter:
            return "\(tawafRounds) / 7 circuits · \(doneItems)/\(step.checklist.count) checked"
        case .saiCounter:
            return "\(saiLaps) / 7 laps · \(doneItems)/\(step.checklist.count) checked"
        case .standard:
            return "\(step.phase.displayName) · \(doneItems)/\(step.checklist.count) checked"
        }
    }
}
