import SwiftUI
import SwiftData

struct AddExpenseSheet: View {
    enum FocusedField: Hashable {
        case name
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @FocusState private var focusedField: FocusedField?

    @State private var viewModel: AddExpenseViewModel?

    var body: some View {
        Group {
            if let viewModel {
                formContent(viewModel: viewModel)
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = AddExpenseViewModel(modelContext: modelContext)
            }
        }
    }

    private func formContent(viewModel: AddExpenseViewModel) -> some View {
        NavigationStack {
            Form {
                HStack {
                    TextField("Expense", text: Binding(
                        get: { viewModel.name },
                        set: { viewModel.name = $0 }
                    ))
                    .focused($focusedField, equals: .name)

                    if !viewModel.name.isEmpty {
                        Button {
                            viewModel.name = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.gray)
                        }
                    }
                }

                Toggle("Repeating", isOn: Binding(
                    get: { viewModel.isRepeating },
                    set: { viewModel.isRepeating = $0 }
                ))
                .toggleStyle(.switch)

                if viewModel.isRepeating {
                    DatePicker("Start Date", selection: Binding(
                        get: { viewModel.repeatStartDate },
                        set: { viewModel.repeatStartDate = $0 }
                    ), displayedComponents: .date)
                    DatePicker("End Date", selection: Binding(
                        get: { viewModel.repeatEndDate },
                        set: { viewModel.repeatEndDate = $0 }
                    ), in: viewModel.repeatStartDate..., displayedComponents: .date)
                    Picker("Frequency", selection: Binding(
                        get: { viewModel.repetitionFrequency },
                        set: { viewModel.repetitionFrequency = $0 }
                    )) {
                        ForEach(RepetitionFrequencyEnum.allCases) { frequency in
                            Text(frequency.rawValue).tag(frequency)
                        }
                    }
                } else {
                    DatePicker("Date", selection: Binding(
                        get: { viewModel.date },
                        set: { viewModel.date = $0 }
                    ), displayedComponents: .date)
                }

                TextField("12,34", value: Binding(
                    get: {
                        if viewModel.value == 0.0 {
                            return nil
                        } else {
                            return viewModel.value
                        }
                    },
                    set: { newValue in
                        viewModel.value = newValue ?? 0.0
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
                        viewModel.save()
                        dismiss()
                    }
                    .disabled(!viewModel.canSave)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    focusedField = .name
                }
            }
        }
    }
}
