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

    private enum Field: Hashable { case name, amount }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    mainSection
                    repeatSection
                }
                .scrollContentBackground(.hidden)

                saveButton
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDismiss() }
                        .foregroundStyle(.red)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    focusedField = .name
                }
            }
        }
    }

    // MARK: Main fields (name, amount, date) – the common path

    private var mainSection: some View {
        Section {
            HStack {
                TextField("What was it?", text: $viewModel.name)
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
                        viewModel.value = parseAmount(newValue)
                    }
            }

            DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
        } header: {
            Text("Details")
        }
    }

    // MARK: Repeat – progressive disclosure

    private var repeatSection: some View {
        Section {
            DisclosureGroup(isExpanded: $viewModel.isRepeating) {
                DatePicker("Start", selection: $viewModel.repeatStartDate, displayedComponents: .date)
                DatePicker("End", selection: $viewModel.repeatEndDate, in: viewModel.repeatStartDate..., displayedComponents: .date)
                Picker("Frequency", selection: $viewModel.repetitionFrequency) {
                    ForEach(RepetitionFrequencyEnum.allCases) { frequency in
                        Text(frequency.rawValue).tag(frequency)
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "repeat")
                        .foregroundStyle(.secondary)
                    Text("Repeat expense")
                }
            }
        }
    }

    // MARK: Primary action

    private var saveButton: some View {
        VStack(spacing: 0) {
            Divider()

            Button {
                viewModel.save()
                onDismiss()
            } label: {
                Text(buttonTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canSave)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color(.systemGroupedBackground))
        }
    }

    private var buttonTitle: String {
        viewModel.isRepeating ? "Add repeating expense" : "Add expense"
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

