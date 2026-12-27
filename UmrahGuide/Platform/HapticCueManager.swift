import UIKit

enum HapticCue: Equatable {
    case roundCompleted
    case yemeniCornerReminder
    case cornerCalibrated
    case greenLightsZone
}

@MainActor
protocol HapticFeedbackPlaying {
    func play(_ cue: HapticCue)
}

@MainActor
final class IOSHapticCueManager: HapticFeedbackPlaying {
    func play(_ cue: HapticCue) {
        switch cue {
        case .roundCompleted:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.success)
        case .yemeniCornerReminder:
            // Distinct calm triple-tap cue felt silently in hand or pocket
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.prepare()
            impact.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                impact.impactOccurred()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                let heavy = UIImpactFeedbackGenerator(style: .heavy)
                heavy.impactOccurred()
            }
        case .cornerCalibrated:
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.prepare()
            impact.impactOccurred()
        case .greenLightsZone:
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.prepare()
            impact.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                impact.impactOccurred()
            }
        }
    }
}
