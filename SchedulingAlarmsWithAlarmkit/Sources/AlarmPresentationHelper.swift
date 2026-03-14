import AlarmKit
import SwiftUI

func createAlarmPresentation() -> AlarmPresentation {
    let stopButton = AlarmButton(
        text: "Dismiss",
        textColor: .white,
        systemImageName: "stop.circle"
    )

    let snoozeButton = AlarmButton(
        text: "Snooze",
        textColor: .white,
        systemImageName: "clock"
    )

    let alert = AlarmPresentation.Alert(
        title: "Wake Up",
        stopButton: stopButton,
        secondaryButton: snoozeButton,
        secondaryButtonBehavior: .countdown
    )

    return AlarmPresentation(alert: alert)
}

func checkAuthorization() async -> Bool {
    let manager = AlarmManager.shared

    switch manager.authorizationState {
    case .notDetermined:
        do {
            let state = try await manager.requestAuthorization()
            return state == .authorized
        } catch {
            print("Authorization failed: \(error)")
            return false
        }
    case .authorized:
        return true
    case .denied:
        return false
    @unknown default:
        return false
    }
}