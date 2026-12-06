import SwiftUI

struct ContentView: View {
    @Environment(HouseStore.self) private var store
    @State private var showingShare = false

    var body: some View {
        @Bindable var bindableStore = store

        Group {
            if store.currentUser == nil {
                AuthView()
            } else {
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        if !store.lists.isEmpty {
                            Picker("Lista", selection: $bindableStore.selectedListId) {
                                ForEach(store.lists) { list in
                                    Label(list.displayTitle(for: store.currentUser?.id), systemImage: list.appScope.systemImage)
                                        .tag(Optional(list.id))
                                }
                            }
                            .pickerStyle(.menu)
                            .onChange(of: store.selectedListId) { _, _ in
                                Task { await store.refreshAll() }
                            }
                        }

                        Spacer()

                        Button {
                            showingShare = true
                        } label: {
                            Label("Compartir", systemImage: "person.2.fill")
                                .font(.caption.weight(.semibold))
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(.bar)

                    if let invite = store.invitations.first {
                        HStack {
                            Text("\(invite.invitedByName) te invitó a \(invite.listName)")
                                .font(.caption.weight(.medium))
                            Spacer()
                            Button("Aceptar") {
                                Task { await store.acceptInvitation(id: invite.id) }
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.mini)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 6)
                        .background(AppTheme.cobalt.opacity(0.12))
                    }

                    TabView {
                        DashboardView()
                            .tabItem {
                                Label("Resumen", systemImage: "house.fill")
                            }

                        FixedLoansView()
                            .tabItem {
                                Label("Fijos", systemImage: "building.columns.fill")
                            }

                        ExpensesView()
                            .tabItem {
                                Label("Compras", systemImage: "cart.fill")
                            }

                        SettingsView()
                            .tabItem {
                                Label("Ingresos", systemImage: "eurosign.circle.fill")
                            }
                    }
                    .tint(AppTheme.accent(for: store.selectedScope))
                }
                .sheet(isPresented: $showingShare) {
                    ShareListSheet()
                }
            }
        }
        .fontDesign(.rounded)
        .task {
            await store.restoreSession()
        }
    }
}
