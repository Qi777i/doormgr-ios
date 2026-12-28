import SwiftUI

/// Door management in the same pure-black + native-glass style as the main
/// screen. Rows are plain black; only the leading icon is glass.
struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var editorRoute: DoorEditorRoute?
    @State private var pendingDelete: DoorProfile?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(Theme.text)
                                    .frame(width: 48, height: 48)
                                    .glassEffect(.regular.interactive(), in: Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Close")

                            Spacer(minLength: 0)
                        }
                        .padding(.top, 8)

                        Text("Settings")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Theme.text)
                            .padding(.top, 22)
                            .padding(.leading, 4)

                        Text("Each door keeps its own bridge URL, token and door ID.")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 6)
                            .padding(.leading, 4)

                        if store.doors.isEmpty {
                            emptyState
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(store.doors) { profile in
                                    doorRow(profile)
                                }
                            }
                            .padding(.top, 18)
                        }

                        addDoorRow
                            .padding(.top, 8)

                        Text("Deleting a door only removes its local configuration. Logs are kept and no command is sent to the door.")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.tertiary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 28)
                            .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $editorRoute) { route in
                DoorEditorView(profile: route.profile).environmentObject(store)
            }
            .confirmationDialog(
                "Delete this door?",
                isPresented: Binding(
                    get: { pendingDelete != nil },
                    set: { if !$0 { pendingDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: pendingDelete
            ) { profile in
                Button("Delete “\(profile.displayName)”", role: .destructive) {
                    store.deleteDoor(profile.id)
                    pendingDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    pendingDelete = nil
                }
            } message: { _ in
                Text("Only the local configuration is removed. Existing logs stay on this device.")
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Rows

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "key.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: 64, height: 64)
                .glassEffect(.regular, in: Circle())

            Text("No Doors")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.text)

            Text("Add a bridge address and door ID to get started.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 52)
    }

    private func doorRow(_ profile: DoorProfile) -> some View {
        let sending = store.isSending(profile.id)

        return HStack(spacing: 8) {
            Button {
                editorRoute = DoorEditorRoute(profile: profile)
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .frame(width: 48, height: 48)
                        .glassEffect(.regular, in: Circle())

                    VStack(alignment: .leading, spacing: 3) {
                        Text(profile.displayName)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(Theme.text)
                            .lineLimit(1)

                        Text(profile.hostLabel)
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }

                    Spacer(minLength: 4)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.text.opacity(0.28))
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableRowStyle())
            .accessibilityLabel("Edit \(profile.displayName)")

            Button(role: .destructive) {
                pendingDelete = profile
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text.opacity(0.42))
                    .frame(width: 42, height: 42)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(sending)
            .opacity(sending ? 0.25 : 1.0)
            .accessibilityLabel("Delete \(profile.displayName)")
        }
    }

    private var addDoorRow: some View {
        Button {
            editorRoute = DoorEditorRoute(profile: nil)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 48, height: 48)
                    .glassEffect(.regular, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Add Door")
                        .font(.system(size: 19, weight: .semibold))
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

private struct DoorEditorRoute: Identifiable {
    let id = UUID()
    let profile: DoorProfile?
}
