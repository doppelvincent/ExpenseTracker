//
//  AddAlertSheet.swift
//  ExpenseTracker
//
//  Created by vincent vincent  on 22.11.24.
//

import SwiftUI
import UserNotifications

struct AddAlertSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedAlertTime: Date
    @Binding var isNotificationSet: Bool
    @Binding var showAlertDatePicker: Bool
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack {
                HStack {
                    Button("Cancel") {
                        showAlertDatePicker = false
                    }
                    .foregroundColor(.red)
                    
                    Spacer()
                    
                    Button("Save") {
                        scheduleNotification(at: selectedAlertTime)
                        showAlertDatePicker = false
                        isNotificationSet = true
                    }
                    .foregroundColor(.blue)
                }
                .padding()
                
                Text("Select Reminder Time")
                    .font(.headline)
                    .padding(.top)
                
                DatePicker(
                    "",
                    selection: $selectedAlertTime,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(UIColor.systemBackground))
                    .shadow(radius: 10)
            )
            .padding()
        }
        .background(
            Color.gray.opacity(showAlertDatePicker ? 0.7 : 0)
                .ignoresSafeArea()
                .onTapGesture {
                    showAlertDatePicker = false
                }
        )
    }
    
    private func scheduleNotification(at time: Date) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                let content = UNMutableNotificationContent()
                content.title = "Add your expense now"
                content.body = "before you forget where your money has gone"
                content.sound = UNNotificationSound.default
                
                // Get hour and minute from the selected time
                let calendar = Calendar.current
                let hour = calendar.component(.hour, from: time)
                let minute = calendar.component(.minute, from: time)
                
                var dateComponents = DateComponents()
                dateComponents.hour = hour
                dateComponents.minute = minute
                
                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: dateComponents,
                    repeats: true
                )
                
                let request = UNNotificationRequest(identifier: "expenseReminder", content: content, trigger: trigger)
                
                UNUserNotificationCenter.current().add(request) { error in
                    if error == nil {
                        DispatchQueue.main.async {
                            isNotificationSet = true
                        }
                    }
                }
            } else if let error {
                isNotificationSet = false
                print(error.localizedDescription)
            }
        }
    }
    
    private func formattedTime(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    AddAlertSheet(
        selectedAlertTime: Binding.constant(Date()),
        isNotificationSet: Binding.constant(true),
        showAlertDatePicker: Binding.constant(true)
    )
}
