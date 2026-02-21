//
//  AddExpenseSheet.swift
//  ExpenseTracker
//

import SwiftUI
import SwiftData

struct AddExpenseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AddExpenseViewModel?

    var body: some View {
        Group {
            if let viewModel {
                AddExpenseForm(viewModel: viewModel, onDismiss: { dismiss() })
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = AddExpenseViewModel(modelContext: modelContext)
            }
        }
    }
}

// MARK: - Form (uses @Bindable for clean bindings)

private struct AddExpenseForm: View {
    @Bindable var viewModel: AddExpenseViewModel
    var onDismiss: () -> Void

    @FocusState private var focusedField: Field?
    @State private var amountText: String = ""

    @State var calendarId: UUID = UUID()

    private enum Field: Hashable { case name, amount, date }
    private enum ScrollAnchor { case repeatSection }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                Form {
                    mainSection
                }
                .onChange(of: viewModel.isRepeating) { _, expanded in
                    if expanded {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(ScrollAnchor.repeatSection, anchor: .top)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDismiss() }
                        .foregroundStyle(.red)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(saveButtonTitle) {
                        viewModel.save()
                        onDismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }

    // MARK: Main fields (name, amount, date) – the common path

    private var mainSection: some View {
        Section {
            HStack {
                TextField("Where did the money go?", text: $viewModel.name)
                    .focused($focusedField, equals: .name)
                    .submitLabel(.next)

                if !viewModel.name.isEmpty {
                    Button {
                        viewModel.name = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            HStack {
                Text("Amount (€)")
                    .foregroundStyle(.secondary)
                Spacer()
                TextField("0,00", text: $amountText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($focusedField, equals: .amount)
                    .onChange(of: amountText) { _, newValue in
                        let sanitized = sanitizeAmountInput(newValue)
                        if sanitized != newValue {
                            amountText = sanitized
                        }
                        let parsed = parseAmount(sanitized)
                        if parsed != viewModel.value {
                            viewModel.value = parsed
                        }
                    }
            }

            Toggle(isOn: $viewModel.isRepeating) {
                Label("Repeating", systemImage: "repeat")
            }

            if viewModel.isRepeating {
                Picker("Frequency", selection: $viewModel.repetitionFrequency) {
                    ForEach(
                        RepetitionFrequencyEnum.allCases,
                        id: \.self
                    ) { frequency in
                        Text(frequency.rawValue).tag(frequency)
                    }
                }
                DatePicker("Start", selection: $viewModel.repeatStartDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .id(calendarId)
                    .onChange(of: viewModel.repeatStartDate) { _, _ in
                        calendarId = UUID()
                    }
                DatePicker("End", selection: $viewModel.repeatEndDate, in: viewModel.repeatStartDate..., displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .id(calendarId)
                    .onChange(of: viewModel.repeatEndDate) { _, _ in
                        calendarId = UUID()
                    }
            } else {
                DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .id(calendarId)
                    .onChange(of: viewModel.date) { _, _ in
                        calendarId = UUID()
                    }
            }
        } header: {
            Text("Details")
        }
    }

    private var saveButtonTitle: String {
        viewModel.isRepeating ? "Add repeating" : "Add expense"
    }

    /// Keeps only digits, at most one comma/dot, and at most 2 digits after it.
    private func sanitizeAmountInput(_ input: String) -> String {
        var seenDecimal = false
        var digitsAfterDecimal = 0
        let maxDecimals = 2

        return input.filter { char in
            if char.isNumber {
                if seenDecimal {
                    guard digitsAfterDecimal < maxDecimals else { return false }
                    digitsAfterDecimal += 1
                }
                return true
            }
            if char == "," || char == "." {
                if seenDecimal { return false }
                seenDecimal = true
                return true
            }
            return false
        }
    }

    /// Parses user input to a number; accepts both "12,50" and "12.50".
    private func parseAmount(_ input: String) -> Double {
        let normalized = input
            .replacingOccurrences(of: ",", with: ".")
            .filter { $0.isNumber || $0 == "." }
        let parts = normalized.split(separator: ".", omittingEmptySubsequences: false)
        if parts.count > 2 {
            return Double(parts.prefix(2).joined(separator: ".")) ?? 0
        }
        return Double(normalized) ?? 0
    }
}

