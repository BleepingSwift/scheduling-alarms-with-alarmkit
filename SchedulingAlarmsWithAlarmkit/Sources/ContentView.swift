import SwiftUI
import AlarmKit

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Timer", systemImage: "timer") {
                TimerSchedulerView()
            }

            Tab("Alarm", systemImage: "alarm") {
                AlarmSchedulerView()
            }

            Tab("Active", systemImage: "list.bullet") {
                ActiveAlarmsView()
            }
        }
    }
}

// MARK: - Timer Scheduler

struct TimerSchedulerView: View {
    @State private var duration: TimeInterval = 300
    @State private var isAuthorized = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Timer Duration") {
                    Picker("Duration", selection: $duration) {
                        Text("1 minute").tag(TimeInterval(60))
                        Text("5 minutes").tag(TimeInterval(300))
                        Text("10 minutes").tag(TimeInterval(600))
                        Text("30 minutes").tag(TimeInterval(1800))
                    }
                }

                Section {
                    Button("Start Timer") {
                        Task { await scheduleTimer() }
                    }
                    .disabled(!isAuthorized)
                }

                Section("Active Alarms") {
                    ForEach((try? AlarmManager.shared.alarms) ?? [], id: \.id) { alarm in
                        HStack {
                            Text("Timer")
                            Spacer()
                            Button("Stop") {
                                Task {
                                    try? await AlarmManager.shared.stop(id: alarm.id)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Timer")
            .task {
                isAuthorized = await checkAuthorization()
            }
        }
    }

    func scheduleTimer() async {
        let stopButton = AlarmButton(
            text: "Done",
            textColor: .white,
            systemImageName: "checkmark"
        )

        let alert = AlarmPresentation.Alert(
            title: "Timer Complete",
            stopButton: stopButton
        )

        let attributes = AlarmAttributes<MorningAlarmData>(
            presentation: AlarmPresentation(alert: alert),
            tintColor: .blue
        )

        do {
            try await AlarmManager.shared.schedule(
                id: UUID(),
                configuration: .timer(
                    duration: duration,
                    attributes: attributes
                )
            )
        } catch {
            print("Failed to schedule: \(error)")
        }
    }
}

// MARK: - Alarm Scheduler

struct AlarmSchedulerView: View {
    @State private var selectedDate = Date().addingTimeInterval(60)
    @State private var scheduleWeekdays = false
    @State private var isAuthorized = false
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Fixed Alarm") {
                    DatePicker("Alarm Time", selection: $selectedDate)

                    Button("Schedule Alarm") {
                        Task { await scheduleFixedAlarm() }
                    }
                    .disabled(!isAuthorized)
                }

                Section("Recurring Alarm") {
                    Text("Monday through Friday at 7:30 AM")
                        .foregroundStyle(.secondary)

                    Button("Schedule Weekday Alarm") {
                        Task { await scheduleWeekdayAlarm() }
                    }
                    .disabled(!isAuthorized)
                }

                if let statusMessage {
                    Section {
                        Text(statusMessage)
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Alarms")
            .task {
                isAuthorized = await checkAuthorization()
            }
        }
    }

    func scheduleFixedAlarm() async {
        let presentation = createAlarmPresentation()

        let attributes = AlarmAttributes<MorningAlarmData>(
            presentation: presentation,
            tintColor: .orange
        )

        do {
            try await AlarmManager.shared.schedule(
                id: UUID(),
                configuration: .init(
                    schedule: .fixed(selectedDate),
                    attributes: attributes
                )
            )
            statusMessage = "Alarm scheduled!"
        } catch {
            statusMessage = "Failed: \(error.localizedDescription)"
        }
    }

    func scheduleWeekdayAlarm() async {
        let presentation = createAlarmPresentation()

        let attributes = AlarmAttributes<MorningAlarmData>(
            presentation: presentation,
            tintColor: .green
        )

        let time = Alarm.Schedule.Relative.Time(hour: 7, minute: 30)
        let recurrence = Alarm.Schedule.Relative.Recurrence.weekly([
            .monday, .tuesday, .wednesday, .thursday, .friday
        ])

        let schedule = Alarm.Schedule.relative(
            Alarm.Schedule.Relative(time: time, repeats: recurrence)
        )

        do {
            try await AlarmManager.shared.schedule(
                id: UUID(),
                configuration: .init(
                    schedule: schedule,
                    attributes: attributes
                )
            )
            statusMessage = "Weekday alarm scheduled!"
        } catch {
            statusMessage = "Failed: \(error.localizedDescription)"
        }
    }
}

// MARK: - Active Alarms

struct ActiveAlarmsView: View {
    var body: some View {
        NavigationStack {
            List {
                if ((try? AlarmManager.shared.alarms) ?? []).isEmpty {
                    ContentUnavailableView(
                        "No Active Alarms",
                        systemImage: "alarm",
                        description: Text("Schedule a timer or alarm to see it here.")
                    )
                } else {
                    ForEach((try? AlarmManager.shared.alarms) ?? [], id: \.id) { alarm in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(alarm.id.uuidString.prefix(8))
                                    .font(.headline)
                                Text("Active")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Button("Stop", role: .destructive) {
                                Task {
                                    try? await AlarmManager.shared.stop(id: alarm.id)
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .navigationTitle("Active Alarms")
        }
    }
}