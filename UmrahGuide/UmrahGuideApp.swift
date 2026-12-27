import SwiftUI
import UIKit

@main
struct UmrahGuideApp: App {
    @StateObject private var store = UmrahStore()

    var body: some Scene {
        WindowGroup {
            UmrahWorkflowView(store: store)
                .preferredColorScheme(store.darkMode ? .dark : .light)
                .onChange(of: store.keepScreenOn) { _, _ in
                    updateIdleTimer()
                }
                .onChange(of: store.currentStepIndex) { _, _ in
                    updateIdleTimer()
                }
                .onAppear {
                    updateIdleTimer()
                }
        }
    }

    private func updateIdleTimer() {
        let isCounterStep = store.currentStep.stepType == .tawafCounter ||
            store.currentStep.stepType == .saiCounter
        UIApplication.shared.isIdleTimerDisabled = store.keepScreenOn && isCounterStep
    }
}
