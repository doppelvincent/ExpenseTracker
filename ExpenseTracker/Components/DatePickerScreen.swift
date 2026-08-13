//
//  DatePickerScreen.swift
//  ExpenseTracker
//
//  A full-screen calendar pushed from the entry form. It replaces the inline
//  `.compact` date pickers, whose popover overlay sat awkwardly on top of the
//  form and could not be dismissed by tapping elsewhere.
//

import SwiftUI

struct DatePickerScreen: View {
    let title: String
    @Binding var date: Date
    /// Optional lower bound, used so a series' end date cannot precede its start.
    var minimumDate: Date?

    var body: some View {
        VStack {
            picker
                .datePickerStyle(.graphical)
                .labelsHidden()
                .padding(.horizontal, 8)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var picker: some View {
        if let minimumDate {
            DatePicker(title, selection: $date, in: minimumDate..., displayedComponents: .date)
        } else {
            DatePicker(title, selection: $date, displayedComponents: .date)
        }
    }
}

/// A form row showing the selected date and pushing `DatePickerScreen` when tapped.
struct DateRowLink: View {
    let title: String
    @Binding var date: Date
    var minimumDate: Date?

    var body: some View {
        NavigationLink {
            DatePickerScreen(title: title, date: $date, minimumDate: minimumDate)
        } label: {
            LabeledContent(title) {
                Text(date, format: .dateTime.day().month(.abbreviated).year())
            }
        }
    }
}
