import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSettings = false
    @State private var showLogs = false
    @State private var showAddDoor = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        GlassEffectContainer(spacing: 10) {
                            HStack(spacing: 12) {
                                settingsButton
                                Spacer(minLength: 0)
                                headerPill
                            }
                        }
                        .padding(.top, 8)

                        Text("Doors")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Theme.text)
                            .padding(.top, 22)
                            .padding(.leading, 4)

                        if store.doors.isEmpty {
                            emptyState
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(store.doors) { profile in
                                    NavigationLink {
                                        DoorDetailView(profileID: profile.id)
                                    } label: {
                                        DoorRow(profile: profile)
                                    }
                                    .buttonStyle(PressableRowStyle())
                                }
                            }
                            .padding(.top, 18)
                        }

                        addDoorRow
                            .padding(.top, store.doors.isEmpty ? 6 : 2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                store.refreshAllStatuses()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView().environmentObject(store)
            }
            .sheet(isPresented: $showLogs) {
                LogsView().environmentObject(store)
            }
            .sheet(isPresented: $showAddDoor) {
                DoorEditorView(profile: nil).environmentObject(store)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Native glass header controls

    private var settingsButton: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: 48, height: 48)
                .glassEffect(.regular.interactive(), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Door management")
    }

    private var headerPill: some View {
        HStack(spacing: 0) {
            Button {
                store.refreshAllStatuses()
            } label: {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 52, height: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh all doors")

            Button {
                showLogs = true
            } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 52, height: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open logs")
        }
        .glassEffect(.regular.interactive(), in: Capsule())
    }

    // MARK: - Door list

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "key.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: 64, height: 64)
                .glassEffect(.regular, in: Circle())

            Text("No Doors")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.text)

            Text("Tap Add Door to configure your first address and door ID.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 56)
    }

    private var addDoorRow: some View {
        Button {
            showAddDoor = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 48, height: 48)
                    .glassEffect(.regular, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Add Door")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Text("Another address or door ID")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.secondary)
                }

                Spacer(minLength: 8)

                Image(systemName: "plus.circle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableRowStyle())
        .accessibilityLabel("Add Door")
    }
}

// MARK: - Minimal door row (black background, system glass icon only)

private struct DoorRow: View {
    @EnvironmentObject private var store: AppStore
    let profile: DoorProfile

    var body: some View {
        let status = store.statusStyle(for: profile)

        HStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: 48, height: 48)
                .glassEffect(.regular, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.displayName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Circle()
                        .fill(status.dot)
                        .frame(width: 7, height: 7)
                    Text(status.text)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.text.opacity(0.88))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.text.opacity(0.28))
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}
