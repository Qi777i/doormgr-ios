import SwiftUI
import UIKit

/// Door actions, presented after tapping a door row. All glass is the native
/// iOS 26 Liquid Glass effect on a pure black background.
struct DoorDetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let profileID: UUID

    @State private var showEditor = false
    @State private var showLogs = false
    @State private var copied = false

    private var profile: DoorProfile? {
        store.door(with: profileID)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let profile {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        topBar(profile)
                        titleBlock(profile)

                        if let result = store.lastResult(for: profileID) {
                            resultBanner(result)
                                .padding(.top, 22)
                        }

                        openButton(profile)
                            .padding(.top, 28)

                        actionGrid(profile)
                            .padding(.top, 14)

                        connectionSection(profile)
                            .padding(.top, 36)

                        footerNote
                            .padding(.top, 26)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 42)
                }
                .task(id: profileID) {
                    if store.snapshot(for: profileID) == nil,
                       store.statusError(for: profileID) == nil,
                       !store.isSending(profileID) {
                        store.refreshStatus(profile)
                    }
                }
            } else {
                missingView
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showEditor) {
            if let profile {
                DoorEditorView(profile: profile).environmentObject(store)
            }
        }
        .sheet(isPresented: $showLogs) {
            LogsView(filterDoorID: profileID).environmentObject(store)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Native glass header

    private func topBar(_ profile: DoorProfile) -> some View {
        GlassEffectContainer(spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .frame(width: 48, height: 48)
                        .glassEffect(.regular.interactive(), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")

                Spacer(minLength: 0)

                HStack(spacing: 0) {
                    Button {
                        store.refreshStatus(profile)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Theme.text)
                            .frame(width: 52, height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isChecking(profile.id) || store.isSending(profile.id))
                    .accessibilityLabel("Refresh status")

                    Button {
                        showEditor = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Theme.text)
                            .frame(width: 52, height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Edit door")
                }
                .glassEffect(.regular.interactive(), in: Capsule())
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Title

    private func titleBlock(_ profile: DoorProfile) -> some View {
        let status = store.statusStyle(for: profile)

        return VStack(alignment: .leading, spacing: 7) {
            Text(profile.displayName)
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(Theme.text)
                .lineLimit(2)
                .minimumScaleFactor(0.80)

            HStack(spacing: 7) {
                Circle()
                    .fill(status.dot)
                    .frame(width: 8, height: 8)
                Text(status.text)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.text.opacity(0.90))
            }

            Text(status.detail)
                .font(.system(size: 14))
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 22)
        .padding(.horizontal, 4)
    }

    // MARK: - Result + primary action

    private func resultBanner(_ result: AttemptResult) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(result.success ? Theme.green : Theme.red)

            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text)
                Text(result.detail)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func openButton(_ profile: DoorProfile) -> some View {
        let sending = store.isSending(profileID)
        let disabled = sending || !profile.isConfigured

        return Button {
            store.unlock(profile)
        } label: {
            HStack(spacing: 14) {
                if sending {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                        .frame(width: 28, height: 28)
                } else {
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .frame(width: 28, height: 28)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(sending ? "Opening…" : "Open Door")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Text(sending ? "Sending request" : "Send one unlock request")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.text.opacity(0.62))
                }

                Spacer(minLength: 8)

                if !sending {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.text.opacity(0.82))
                }
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 76)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Capsule())
        .disabled(disabled)
        .opacity(disabled ? 0.42 : 1.0)
        .accessibilityLabel("Open Door")
    }

    // MARK: - Secondary actions

    private func actionGrid(_ profile: DoorProfile) -> some View {
        let checking = store.isChecking(profileID)
        let sending = store.isSending(profileID)

        return LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {
            secondaryAction(
                icon: checking ? "arrow.triangle.2.circlepath" : "arrow.clockwise",
                title: checking ? "Checking…" : "Refresh Status",
                subtitle: "Online / lock state"
            ) {
                store.refreshStatus(profile)
            }
            .disabled(checking || sending)
            .opacity((checking || sending) ? 0.45 : 1.0)

            secondaryAction(
                icon: copied ? "checkmark.circle.fill" : "doc.on.doc.fill",
                title: copied ? "Copied" : "Copy Address",
                subtitle: "Bridge URL only"
            ) {
                copyAddress(profile)
            }
            .disabled(profile.trimmedBaseURL.isEmpty)
            .opacity(profile.trimmedBaseURL.isEmpty ? 0.45 : 1.0)

            secondaryAction(
                icon: "clock.arrow.circlepath",
                title: "Door Logs",
                subtitle: "This door only"
            ) {
                showLogs = true
            }

            secondaryAction(
                icon: "slider.horizontal.3",
                title: "Edit Config",
                subtitle: "URL / token / ID"
            ) {
                showEditor = true
            }
        }
    }

    private func secondaryAction(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .frame(height: 22)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func copyAddress(_ profile: DoorProfile) {
        let value = profile.trimmedBaseURL
        guard !value.isEmpty else { return }
        UIPasteboard.general.string = value
        copied = true
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    // MARK: - Plain connection info (no colored panels)

    private func connectionSection(_ profile: DoorProfile) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("CONNECTION")
                .font(.system(size: 12, weight: .bold))
                .tracking(0.9)
                .foregroundStyle(Theme.secondary)

            infoRow(
                label: "Bridge URL",
                value: profile.trimmedBaseURL.isEmpty ? "Not set" : profile.trimmedBaseURL,
                monospaced: true
            )

            Divider().overlay(Theme.hairline)

            infoRow(
                label: "Door ID",
                value: profile.trimmedDoorID.isEmpty ? "Not set" : profile.trimmedDoorID,
                monospaced: true
            )

            Divider().overlay(Theme.hairline)

            infoRow(
                label: "Access Token",
                value: profile.trimmedToken.isEmpty ? "Not set" : "••••••••••••",
                monospaced: false
            )

            if let checked = store.lastChecked(for: profileID) {
                Divider().overlay(Theme.hairline)

                infoRow(
                    label: "Last checked",
                    value: checked.formatted(date: .omitted, time: .shortened),
                    monospaced: false
                )
            }

            if let error = store.statusError(for: profileID) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.red)
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.red.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(2)
                }
            }
        }
        .padding(.horizontal, 4)
    }

    private func infoRow(label: String, value: String, monospaced: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.secondary)
            Text(value)
                .font(.system(size: 15, weight: .regular, design: monospaced ? .monospaced : .default))
                .foregroundStyle(Theme.text)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var footerNote: some View {
        Text("Only one unlock request is sent. There is no lock button; the controller or relay restores the magnet automatically. Configuration stays on this device.")
            .font(.system(size: 12))
            .foregroundStyle(Theme.tertiary)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 4)
    }

    // MARK: - Deleted door

    private var missingView: some View {
        VStack(spacing: 14) {
            Image(systemName: "trash")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: 64, height: 64)
                .glassEffect(.regular, in: Circle())

            Text("Door not found")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.text)

            Text("This door was removed from the local configuration.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)

            Button("Back to Doors") {
                dismiss()
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Theme.text)
            .padding(.horizontal, 22)
            .frame(minHeight: 50)
            .glassEffect(.regular.interactive(), in: Capsule())
            .buttonStyle(.plain)
            .padding(.top, 6)
        }
        .padding(.horizontal, 28)
    }
}
