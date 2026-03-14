import AppIntents
import AlarmKit

struct DismissAlarmIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Dismiss Alarm"

    @Parameter(title: "Alarm ID")
    var alarmID: String

    func perform() async throws -> some IntentResult {
        return .result()
    }
}