import SwiftUI

struct AddExpenseSheet: View {
    enum FocusedField: Hashable {
        case name
    }
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var name: String = ""
    @State private var date: Date = .now
    @State private var value: Double = 0.0
    
    @State private var repeatStartDate: Date = .now
    @State private var repeatEndDate: Date = .now
    
    @State private var isRepeating: Bool = false
    @State private var repetitionFrequency: RepetitionFrequencyEnum = .daily
    
    @FocusState private var focusedField: FocusedField?
    
    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    TextField("Expense", text: $name)
                        .focused($focusedField, equals: .name)
                    
                    if !name.isEmpty {
                        Button {
                            name = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.gray)
                        }
                    }
                }
                
                Toggle("Repeating", isOn: $isRepeating)
                    .toggleStyle(.switch)
                
                if isRepeating {
                    DatePicker("Start Date", selection: $repeatStartDate, displayedComponents: .date)
                    DatePicker("End Date", selection: $repeatEndDate, in: repeatStartDate..., displayedComponents: .date)
                    Picker("Frequency", selection: $repetitionFrequency) {
                        ForEach(RepetitionFrequencyEnum.allCases) { frequency in
                            Text(frequency.rawValue).tag(frequency)
                        }
                    }
                } else {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                TextField("12,34", value: Binding(
                    get: {
                        if value == 0.0 {
                            return nil
                        } else {
                            return value
                        }
                    },
                    set: { newValue in
                        value = newValue ?? 0.0
                    }
                ), format: .currency(code: "EUR"))
                .keyboardType(.decimalPad)
            }
            .navigationTitle("New expense")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.red)
                }
                
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Save") {
                        if isRepeating {
                            saveRepeatingExpense()
                        } else {
                            let expense = Expense(name: name, date: date, value: value)
                            context.insert(expense)
                        }
                        dismiss()
                    }
                    .disabled(
                        name
                            .trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty || value == 0.0
                    )
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.focusedField = .name
                }
            }
        }
    }
    
    private func saveRepeatingExpense() {
        var currentDate = resetTimeComponents(of: repeatStartDate)
        let endDate = resetTimeComponents(of: repeatEndDate)
        let calendar = Calendar.current
        let interval: DateComponents
        
        switch repetitionFrequency {
        case .daily:
            interval = DateComponents(day: 1)
        case .weekly:
            interval = DateComponents(weekOfYear: 1)
        case .monthly:
            interval = DateComponents(month: 1)
        case .yearly:
            interval = DateComponents(year: 1)
        }
        
        // Iterate from start date to end date inclusively
        while currentDate <= endDate {
            let expense = Expense(name: name, date: currentDate, value: value)
            context.insert(expense)
            currentDate = calendar.date(byAdding: interval, to: currentDate) ?? currentDate
        }
    }
    
    private func resetTimeComponents(of date: Date) -> Date {
        return Calendar.current.startOfDay(for: date)
    }
}
