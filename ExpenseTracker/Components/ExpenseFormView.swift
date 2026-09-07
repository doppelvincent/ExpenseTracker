//
//  ExpenseFormView.swift
//  ExpenseTracker
//
//  One full-screen form for both creating and editing an entry, replacing the
//  two inconsistent bottom sheets (AddExpenseSheet / UpdateExpenseSheet).
//  Dates are picked on a pushed calendar screen rather than an inline overlay.
//

import SwiftUI
import SwiftData

struct ExpenseFormView: View {
    let mode: ExpenseFormViewModel.Mode
    /// Supplies the other occurrences of a series, so an edit can be applied to
    /// all of them. Defaults to "no siblings" for previews and standalone use.
    var siblingsProvider: @MainActor (Expense) -> [Expense] = { _ in [] }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ExpenseFormViewModel?

    var body: some View {
        Group {
            if let viewModel {
                ExpenseForm(viewModel: viewModel, onDismiss: { dismiss() })
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = ExpenseFormViewModel(
                    mode: mode,
                    repository: SwiftDataExpenseRepository(modelContext: modelContext),
                    siblingsProvider: siblingsProvider
                )
            }
        }
    }
}

// MARK: - Form (uses @Bindable for clean bindings)

private struct ExpenseForm: View {
    @Bindable var viewModel: ExpenseFormViewModel
    var onDismiss: () -> Void

    @FocusState private var isNameFocused: Bool
    @State private var isShowingScopeDialog = false

    var body: some View {
        NavigationStack {
            Form {
                kindSection
                detailsSection
            }
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(viewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.saveButtonTitle) { attemptSave() }
                        .fontWeight(.semibold)
                        .disabled(!viewModel.canSave)
                }
            }
            .confirmationDialog(
                "This entry repeats.",
                isPresented: $isShowingScopeDialog,
                titleVisibility: .visible
            ) {
                Button("This entry") { save(scope: .thisEntry) }
                Button("All in series") { save(scope: .allInSeries) }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Apply your changes to this entry only, or to every entry in the series?")
            }
        }
    }

    // MARK: Sections

    private var kindSection: some View {
        Section {
            Picker("Kind", selection: $viewModel.kind) {
                ForEach(EntryKind.allCases) { kind in
                    Text(kind.title).tag(kind)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }

    /// Ordered the way the entry is usually thought of: what it was, whether it
    /// recurs, when it happened, and only then how much it was.
    private var detailsSection: some View {
        Section {
            nameField

            if !viewModel.isEditing {
                repeatToggle

                if viewModel.isRepeating {
                    frequencyPicker
                }
            }

            dateRows

            Amount(value: $viewModel.value)
        } header: {
            Text("Details")
        } footer: {
            if viewModel.isRepeating {
                Text("Every occurrence is created now and stays linked, so you can edit or delete the whole series later.")
            }
        }
        .onChange(of: viewModel.repeatStartDate) { _, newStart in
            if viewModel.repeatEndDate < newStart {
                viewModel.repeatEndDate = newStart
            }
        }
    }

    // MARK: Rows

    private var nameField: some View {
        HStack {
            TextField(namePlaceholder, text: $viewModel.name)
                .focused($isNameFocused)
                .submitLabel(.done)

            if !viewModel.name.isEmpty {
                Button {
                    viewModel.name = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var repeatToggle: some View {
        Toggle(isOn: $viewModel.isRepeating.animation(.easeInOut(duration: 0.2))) {
            Label("Repeating", systemImage: "repeat")
        }
    }

    private var frequencyPicker: some View {
        Picker("Frequency", selection: $viewModel.repetitionFrequency) {
            ForEach(RepetitionFrequencyEnum.allCases) { frequency in
                Text(frequency.rawValue).tag(frequency)
            }
        }
    }

    /// A repeating entry is bounded by a start and an end; a one-off has a
    /// single date.
    @ViewBuilder
    private var dateRows: some View {
        if viewModel.isRepeating {
            DateRowLink(title: "Start", date: $viewModel.repeatStartDate)
            DateRowLink(
                title: "End",
                date: $viewModel.repeatEndDate,
                minimumDate: viewModel.repeatStartDate
            )
        } else {
            DateRowLink(title: "Date", date: $viewModel.date)
        }
    }

    private var namePlaceholder: String {
        viewModel.kind == .income ? "Where did the money come from?" : "Where did the money go?"
    }

    // MARK: Saving

    private func attemptSave() {
        if viewModel.needsScopePrompt {
            isShowingScopeDialog = true
        } else {
            save(scope: .thisEntry)
        }
    }

    private func save(scope: ExpenseFormViewModel.EditScope) {
        viewModel.save(scope: scope)
        onDismiss()
    }
}
