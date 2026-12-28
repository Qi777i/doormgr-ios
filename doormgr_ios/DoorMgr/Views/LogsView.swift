import SwiftUI

/// Logs in the same black + native glass language. No colored cards: status is
/// a small icon inside a glass circle, text is white/secondary, separators are
/// hairline white.
struct LogsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let filterDoorID: UUID?

    @State private var showClearConfirm = false

    init(filterDoorID: UUID? = nil) {
        self.filterDoorID = filterDoorID
    }

    private var scopedLogs: [DoorLog] {
        store.logs(for: filterDoorID)
    }

    private var exportText: String {
        scopedLogs.map(\.exportLine).joined(separator: "\n")
    }

    private var title: String? {
        guard let filterDoorID else { return nil }
        return store.door(with: filterDoorID)?.displayName
    }

    private var successCount: Int {
        scopedLogs.filter { $0.success }.count
    }

    private var failureCount: Int {
        scopedLogs.count - successCount
    }

    private var subtitle: String {
        let base = "\(scopedLogs.count) records · \(successCount) success · \(failureCount) failed"
        if let title {
            return "\(title) · \(base)"
        }
        return base
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        topBar

                        Text("Logs")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Theme.text)
                            .padding(.top, 22)
                            .padding(.leading, 4)

                        Text(subtitle)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(2)
                            .padding(.top, 6)
                            .padding(.leading, 4)

                        if scopedLogs.isEmpty {
                            emptyState
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(scopedLogs) { log in
                                    LogRow(log: log)
                                }
                            }
                            .padding(.top, 16)
                        }

                        Text("Logs stay on this device and keep the latest 500 attempts. Exports never include the access token.")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.tertiary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 24)
                            .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(
                filterDoorID == nil ? "Clear all logs?" : "Clear logs for this door?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button(
                    filterDoorID == nil ? "Clear All" : "Clear Door Logs",
                    role: .destructive
                ) {
                    store.clearLogs(for: filterDoorID)
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(
                    filterDoorID == nil
                        ? "This removes every log on this device. It cannot be undone."
                        : "Only this door's logs are removed. Other doors are not affected."
                )
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Native glass top bar

    private var topBar: some View {
        GlassEffectContainer(spacing: 10) {
            HStack(spacing: 12) {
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
                .accessibilityLabel("Close logs")

                Spacer(minLength: 0)

                if scopedLogs.isEmpty {
                    Color.clear
                        .frame(width: 48, height: 48)
                } else {
                    HStack(spacing: 0) {
                        ShareLink(item: exportText) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Theme.text)
                                .frame(width: 52, height: 48)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Export logs")

                        Button {
                            showClearConfirm = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Theme.text)
                                .frame(width: 52, height: 48)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear logs")
                    }
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
            }
        }
        .padding(.top, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.text)
                .frame(width: 64, height: 64)
                .glassEffect(.regular, in: Circle())

            Text("No Logs")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Theme.text)

            Text(
                filterDoorID == nil
                    ? "Every unlock attempt will appear here, successful or not."
                    : "This door has no attempts yet. Open it from the door detail screen to create one."
            )
            .font(.system(size: 14))
            .foregroundStyle(Theme.secondary)
            .multilineTextAlignment(.center)
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 22)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 68)
    }
}

// MARK: - Plain log row

private struct LogRow: View {
    let log: DoorLog

    private var color: Color {
        log.success ? Theme.green : Theme.red
    }

    private var metaLine: String {
        var parts: [String] = []
        if let status = log.httpStatus { parts.append("HTTP \(status)") }
        if let duration = log.durationMs { parts.append("\(duration) ms") }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: log.success ? "checkmark" : "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .glassEffect(.regular, in: Circle())

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(log.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.text)
                            .lineLimit(1)

                        Spacer(minLength: 6)

                        Text(log.date, format: .dateTime.month().day().hour().minute().second())
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(Theme.tertiary)
                            .lineLimit(1)
                    }

                    Text(log.detail)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(2)

                    HStack(spacing: 6) {
                        Text(log.doorName)
                            .lineLimit(1)
                        Text("·")
                        Text(log.doorID.isEmpty ? "No ID" : log.doorID)
                            .lineLimit(1)
                        if let host = log.endpointHost, !host.isEmpty {
                            Text("·")
                            Text(host)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.tertiary)

                    if !metaLine.isEmpty {
                        Text(metaLine)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.tertiary)
                    }
                }
            }
            .padding(.vertical, 14)

            Divider().overlay(Theme.hairline)
        }
    }
}
