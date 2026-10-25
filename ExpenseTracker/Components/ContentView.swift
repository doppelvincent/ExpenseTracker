import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(NotificationRouter.self) private var notificationRouter
    @Query(sort: \Expense.date) private var expenses: [Expense]
    @State private var viewModel: ExpenseTrackerViewModel?
    @State private var hasFinishedLoading = false
    @State private var showWelcomeOnNextActive = false

    private let welcomeDelaySeconds: Double = 0.5

    var body: some View {
        Group {
            if hasFinishedLoading, let viewModel {
                MainTabView(viewModel: viewModel)
            } else {
                WelcomeView()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: hasFinishedLoading)
        .onAppear {
            runWelcomeFlow()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .inactive, .background:
                showWelcomeOnNextActive = true
                hasFinishedLoading = false
            case .active:
                if showWelcomeOnNextActive {
                    showWelcomeOnNextActive = false
                    runWelcomeFlow()
                }
            @unknown default:
                break
            }
        }
        .onChange(of: expenses) { _, newExpenses in
            viewModel?.expenses = newExpenses
        }
        // Wait for the tab view to be on screen so the sheet presents cleanly.
        .onChange(of: hasFinishedLoading) { _, _ in presentSheetForPendingNotification() }
        .onChange(of: notificationRouter.hasPendingAddExpense) { _, _ in
            presentSheetForPendingNotification()
        }
    }

    private func presentSheetForPendingNotification() {
        guard hasFinishedLoading, let viewModel, notificationRouter.consumePendingAddExpense() else {
            return
        }
        viewModel.presentNewExpenseSheet()
    }

    private func runWelcomeFlow() {
        let viewModel = makeOrReuseViewModel()
        viewModel.expenses = expenses

        Task {
            await viewModel.refreshReminderState()
            try? await Task.sleep(nanoseconds: UInt64(welcomeDelaySeconds * 1_000_000_000))
            await MainActor.run {
                hasFinishedLoading = true
            }
        }
    }

    private func makeOrReuseViewModel() -> ExpenseTrackerViewModel {
        if let viewModel {
            return viewModel
        }
        let viewModel = ExpenseTrackerViewModel(
            repository: SwiftDataExpenseRepository(modelContext: modelContext),
            reminderService: NotificationReminderService()
        )
        self.viewModel = viewModel
        return viewModel
    }
}

#Preview {
    ContentView()
        .environment(NotificationRouter())
        .modelContainer(for: Expense.self, inMemory: true)
}
