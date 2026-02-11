//
//  AddAlertSheet.swift
//  ExpenseTracker
//

import SwiftUI
import UserNotifications

struct AddAlertSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedAlertTime: Date
    @Binding var isNotificationSet: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Choose when you want to be reminded to log your expenses.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                DatePicker(
                    "Time",
                    selection: $selectedAlertTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()

                Spacer(minLength: 0)
            }
            .padding(.top, 8)
            .navigationTitle("Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.red)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        scheduleNotification(at: selectedAlertTime)
                        isNotificationSet = true
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func scheduleNotification(at time: Date) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                let content = UNMutableNotificationContent()
                content.title = "Add your expense now"
                content.body = "before you forget where your money has gone"
                content.sound = UNNotificationSound.default

                let calendar = Calendar.current
                var dateComponents = DateComponents()
                dateComponents.hour = calendar.component(.hour, from: time)
                dateComponents.minute = calendar.component(.minute, from: time)

                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: dateComponents,
                    repeats: true
                )
                let request = UNNotificationRequest(
                    identifier: "expenseReminder",
                    content: content,
                    trigger: trigger
                )

                UNUserNotificationCenter.current().add(request) { addError in
                    if addError == nil {
                        DispatchQueue.main.async {
                            isNotificationSet = true
                        }
                    }
                }
            } else if error != nil {
                // Permission denied or error — reminder will not be set; user can retry from settings.
            }
        }
    }
}

#Preview {
    AddAlertSheet(
        selectedAlertTime: .constant(Date()),
        isNotificationSet: .constant(false)
    )
}
