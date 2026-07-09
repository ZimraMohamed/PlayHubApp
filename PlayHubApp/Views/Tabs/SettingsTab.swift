import SwiftUI

struct SettingsTab: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @AppStorage("dailyChallengeHour") private var dailyChallengeHour = 9
    @AppStorage("dailyChallengeMinute") private var dailyChallengeMinute = 0
    @State private var showResetConfirmation = false
    @State private var challengeTime = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground(colors: [
                    Color(red: 0.08, green: 0.09, blue: 0.16),
                    Color(red: 0.12, green: 0.08, blue: 0.20)
                ])

                List {
                    Section {
                        Toggle(isOn: $notificationsEnabled) {
                            Label("Notifications", systemImage: "bell.fill")
                                .foregroundColor(.white)
                        }
                        .tint(.purple)
                        .onChange(of: notificationsEnabled) { _, newValue in
                            if newValue {
                                NotificationService.shared.requestAuthorization()
                                scheduleNotification()
                            } else {
                                NotificationService.shared.cancelDailyChallenge()
                            }
                        }
                    }

                    Section("Daily Challenge") {
                        DatePicker(
                            "Reminder Time",
                            selection: $challengeTime,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        .disabled(!notificationsEnabled)
                        .onChange(of: challengeTime) { _, _ in
                            if notificationsEnabled {
                                scheduleNotification()
                            }
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            showResetConfirmation = true
                        } label: {
                            Label("Reset All Stats", systemImage: "arrow.counterclockwise")
                                .foregroundColor(.red)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .confirmationDialog(
                "Reset all stats?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset All", role: .destructive) {
                    SessionStore.shared.clearAllSessions()
                    UserDefaults.standard.removeObject(forKey: "tapFrenzyHighScore")
                    UserDefaults.standard.removeObject(forKey: "lightItUpHighScore")
                    UserDefaults.standard.removeObject(forKey: "quizRushHighScore")
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all game history and high scores. This action cannot be undone.")
            }
            .onAppear {
                var components = DateComponents()
                components.hour = dailyChallengeHour
                components.minute = dailyChallengeMinute
                challengeTime = Calendar.current.date(from: components) ?? Date()
            }
        }
        .preferredColorScheme(.dark)
    }

    private func scheduleNotification() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: challengeTime)
        dailyChallengeHour = components.hour ?? 9
        dailyChallengeMinute = components.minute ?? 0
        NotificationService.shared.scheduleDailyChallenge(at: challengeTime)
    }
}
