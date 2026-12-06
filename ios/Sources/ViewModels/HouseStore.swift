import Foundation
import Observation

@MainActor
@Observable
final class HouseStore {
    var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: "casagastos_server_url") }
    }
    var authToken: String {
        didSet { KeychainHelper.saveToken(authToken) }
    }

    var currentUser: UserProfile?
    var lists: [ExpenseList] = []
    var invitations: [PendingInvitation] = []
    var selectedListId: Int?
    var selectedMonth: String = AppFormatters.currentMonthString()

    var summary: MonthlySummary?
    var fixedExpenses: [FixedExpense] = []
    var expenses: [VariableExpense] = []
    var incomes: [Income] = []
    var isLoading = false
    var errorMessage: String?

    var activeList: ExpenseList? {
        lists.first(where: { $0.id == selectedListId }) ?? lists.first
    }

    var selectedScope: AppScope {
        activeList?.appScope ?? .casa
    }

    init() {
        self.serverURL = UserDefaults.standard.string(forKey: "casagastos_server_url") ?? "http://localhost:3001"
        self.authToken = KeychainHelper.loadToken()
    }

    private var client: APIClient {
        APIClient(baseURLString: serverURL, token: authToken)
    }

    private func applyAuth(_ res: AuthResponse) {
        if let token = res.token {
            authToken = token
        }
        currentUser = res.user
        lists = res.lists
        invitations = res.invitations
        if selectedListId == nil || !res.lists.contains(where: { $0.id == selectedListId }) {
            selectedListId = res.lists.first?.id
        }
    }

    func restoreSession() async {
        guard !authToken.isEmpty else { return }
        do {
            let me = try await client.fetchMe()
            applyAuth(me)
            await refreshAll()
        } catch {
            authToken = ""
            currentUser = nil
        }
    }

    func login(email: String, password: String) async -> Bool {
        errorMessage = nil
        do {
            let res = try await client.login(email: email, password: password)
            applyAuth(res)
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func register(name: String, email: String, password: String) async -> Bool {
        errorMessage = nil
        do {
            let res = try await client.register(name: name, email: email, password: password)
            applyAuth(res)
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func logout() async {
        try? await client.logout()
        authToken = ""
        currentUser = nil
        lists = []
        selectedListId = nil
        summary = nil
    }

    func deleteAccount() async -> Bool {
        do {
            try await client.deleteAccount()
            authToken = ""
            currentUser = nil
            lists = []
            selectedListId = nil
            summary = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func invite(email: String) async -> Bool {
        guard let listId = activeList?.id else { return false }
        do {
            try await client.inviteToList(listId: listId, email: email)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func joinByCode(_ code: String) async -> Bool {
        do {
            let joined = try await client.joinByCode(code)
            await restoreSession()
            selectedListId = joined.id
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func createList(name: String, kind: String) async -> Bool {
        do {
            let created = try await client.createList(name: name, kind: kind)
            await restoreSession()
            selectedListId = created.id
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteList(id: Int) async -> Bool {
        do {
            try await client.deleteList(id: id)
            if selectedListId == id {
                selectedListId = nil
            }
            await restoreSession()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func acceptInvitation(id: Int) async {
        do {
            try await client.acceptInvitation(id: id)
            await restoreSession()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func declineInvitation(id: Int) async {
        do {
            try await client.declineInvitation(id: id)
            await restoreSession()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func shiftMonth(by delta: Int) async {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM"
        guard let current = f.date(from: selectedMonth),
              let next = Calendar.current.date(byAdding: .month, value: delta, to: current) else { return }
        selectedMonth = f.string(from: next)
        await refreshAll()
    }

    func refreshAll() async {
        guard let listId = activeList?.id else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let sumTask = client.fetchSummary(month: selectedMonth, listId: listId)
            async let fixTask = client.fetchFixedExpenses(listId: listId)
            async let expTask = client.fetchExpenses(month: selectedMonth, listId: listId)
            async let incTask = client.fetchIncomes(month: selectedMonth, listId: listId)

            let (sum, fix, exp, inc) = try await (sumTask, fixTask, expTask, incTask)
            summary = sum
            fixedExpenses = fix
            expenses = exp
            incomes = inc
        } catch APIError.unauthorized {
            authToken = ""
            currentUser = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addFixedExpense(_ payload: CreateFixedExpensePayload) async -> Bool {
        do {
            _ = try await client.createFixedExpense(payload)
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteFixedExpense(id: Int) async {
        do {
            try await client.deleteFixedExpense(id: id)
            await refreshAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addExpense(_ payload: CreateVariableExpensePayload) async -> Bool {
        do {
            _ = try await client.createExpense(payload)
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteExpense(id: Int) async {
        do {
            try await client.deleteExpense(id: id)
            await refreshAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addIncome(_ payload: CreateIncomePayload) async -> Bool {
        do {
            _ = try await client.createIncome(payload)
            await refreshAll()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteIncome(id: Int) async {
        do {
            try await client.deleteIncome(id: id)
            await refreshAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
