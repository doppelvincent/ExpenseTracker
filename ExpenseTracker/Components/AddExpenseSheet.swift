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
                viewModel = AddExpenseViewModel(
                    repository: SwiftDataExpenseRepository(modelContext: modelContext)
                )
            }
        }
    }
}

// MARK: - Form (uses @Bindable for clean bindings)

private struct AddExpenseForm: View {
    @Bindable var viewModel: AddExpenseViewModel
    var onDismiss: () -> Void

    @FocusState private var focusedField: Field?

    private enum Field: Hashable { case name }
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

            Amount(value: $viewModel.value)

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
                DatePicker("End", selection: $viewModel.repeatEndDate, in: viewModel.repeatStartDate..., displayedComponents: .date)
                    .datePickerStyle(.compact)
            } else {
                DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
                    .datePickerStyle(.compact)
            }
        } header: {
            Text("Details")
        }
    }

    private var saveButtonTitle: String {
        viewModel.isRepeating ? "Add repeating" : "Add expense"
    }
}

