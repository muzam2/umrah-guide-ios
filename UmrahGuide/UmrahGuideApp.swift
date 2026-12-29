import SwiftUI
import UIKit

@main
struct UmrahGuideApp: App {
    @StateObject private var store = UmrahStore()

    var body: some Scene {
        WindowGroup {
            Group {
                switch store.selectedMode {
                case nil:
                    ModeSelectorView(store: store)
                case .tawafOnly:
                    TawafOnlyView(store: store)
                case .umrah:
                    UmrahWorkflowView(store: store)
                }
            }
            .preferredColorScheme(store.darkMode ? .dark : .light)
            .onChange(of: store.keepScreenOn) { _, _ in
                updateIdleTimer()
            }
            .onChange(of: store.currentStepIndex) { _, _ in
                updateIdleTimer()
            }
            .onChange(of: store.selectedMode) { _, _ in
                updateIdleTimer()
            }
            .onChange(of: store.tawafOnlyStepIndex) { _, _ in
                updateIdleTimer()
            }
            .onAppear {
                updateIdleTimer()
            }
        }
    }

    private func updateIdleTimer() {
        let isCounterActive = store.isTawafActive || store.isSaiActive
        UIApplication.shared.isIdleTimerDisabled = store.keepScreenOn && isCounterActive
    }
}
