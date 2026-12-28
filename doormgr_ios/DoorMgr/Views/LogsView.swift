import SwiftUI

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

    private var title: String {
        if let filterDoorID, let door = store.door(with: filterDoorID) {
            return "\(door.displayName) · 日志"
        }
        return filterDoorID == nil ? "开锁日志" : "门禁日志"
    }

    private var successCount: Int {
        scopedLogs.filter { $0.success }.count
    }

    private var failureCount: Int {
        scopedLogs.count - successCount
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        topBar

                        if scopedLogs.isEmpty {
                            emptyState
                        } else {
                            summaryCard
                            LazyVStack(spacing: 11) {
                                ForEach(scopedLogs) { log in
                                    LogRowCard(log: log)
                                }
                            }
                        }

                        footerNote
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 38)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(
                filterDoorID == nil ? "清空全部开锁日志？" : "清空这个门禁的日志？",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button(
                    filterDoorID == nil ? "清空全部" : "清空该门禁",
                    role: .destructive
                ) {
                    store.clearLogs(for: filterDoorID)
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text(
                    filterDoorID == nil
                        ? "清空后无法恢复，其它门禁的日志也会一起删除。"
                        : "只清空这个门禁的日志，其它门禁的记录不受影响。"
                )
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: Theme.accent2,
                    radius: 16,
                    minHeight: 46,
                    horizontalPadding: 0,
                    fillWidth: false
                )
            )
            .accessibilityLabel("关闭日志")

            Spacer(minLength: 4)

            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                Text("\(scopedLogs.count) 条记录")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 4)

            if scopedLogs.isEmpty {
                Color.clear
                    .frame(width: 46, height: 46)
            } else {
                ShareLink(item: exportText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 46, height: 46)
                }
                .buttonStyle(
                    GlassPressStyle(
                        tint: Theme.cyan,
                        radius: 16,
                        minHeight: 46,
                        horizontalPadding: 0,
                        fillWidth: false
                    )
                )
                .accessibilityLabel("导出日志")
            }
        }
    }

    // MARK: - Summary

    private var summaryCard: some View {
        HStack(spacing: 10) {
            metric(value: "\(successCount)", label: "成功", color: Theme.green)
            metric(value: "\(failureCount)", label: "失败", color: Theme.red)

            Spacer(minLength: 4)

            Button {
                showClearConfirm = true
            } label: {
                Label("清空", systemImage: "trash")
                    .foregroundStyle(Theme.red.opacity(0.94))
                    .padding(.horizontal, 12)
                    .frame(minHeight: 38)
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: Theme.red,
                    radius: 16,
                    prominence: 0.08,
                    minHeight: 38,
                    horizontalPadding: 0,
                    fillWidth: false
                )
            )
            .accessibilityLabel("清空日志")
        }
        .padding(14)
        .liquidGlass(radius: 23, tint: Theme.accent, prominence: 0.06)
    }

    private func metric(value: String, label: String, color: Color) -> some View {
        HStack(spacing: 7) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
                .shadow(color: color.opacity(0.8), radius: 4)
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text)
            Text(label)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Empty / footer

    private var emptyState: some View {
        VStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.accent2.opacity(0.16))
                    .frame(width: 68, height: 68)
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(Theme.accent2)
            }

            Text("暂无开锁日志")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text)

            Text(
                filterDoorID == nil
                    ? "每次点“开锁”后，无论成功还是失败，都会记录在这里。"
                    : "这个门禁还没有开锁记录。回到门禁详情点一次“开锁”就会写入。"
            )
            .font(.system(size: 13))
            .foregroundStyle(Theme.muted)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 20)
        .liquidGlass(radius: 30, tint: Theme.accent2, prominence: 0.10)
    }

    private var footerNote: some View {
        Text("日志只保存在这台手机上，最多保留最近 500 条。\n导出文本不包含访问令牌；地址只记录主机和端口。")
            .font(.system(size: 11.3))
            .foregroundStyle(Theme.dim)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 8)
            .padding(.top, 2)
    }
}

// MARK: - Log row

private struct LogRowCard: View {
    let log: DoorLog

    private var color: Color {
        log.success ? Theme.green : Theme.red
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.16))
                    .frame(width: 38, height: 38)
                    .overlay(Circle().stroke(color.opacity(0.28), lineWidth: 1))
                Image(systemName: log.success ? "checkmark" : "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(log.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)

                    Spacer(minLength: 6)

                    Text(log.date, format: .dateTime.month().day().hour().minute().second())
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(Theme.dim)
                        .lineLimit(1)
                }

                Text(log.detail)
                    .font(.system(size: 13))
                    .foregroundStyle(
                        log.success
                            ? Theme.muted
                            : Color(red: 1.0, green: 0.78, blue: 0.82)
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)

                HStack(spacing: 6) {
                    Text(log.doorName)
                        .lineLimit(1)
                    Text("·")
                    Text(log.doorID.isEmpty ? "未填 ID" : log.doorID)
                        .lineLimit(1)
                    if let host = log.endpointHost, !host.isEmpty {
                        Text("·")
                        Text(host)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                .foregroundStyle(Theme.dim)

                HStack(spacing: 7) {
                    if let status = log.httpStatus {
                        metaTag("HTTP \(status)", tint: log.success ? Theme.green : Theme.red)
                    }
                    if let duration = log.durationMs {
                        metaTag("\(duration) ms", tint: Theme.cyan)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(14)
        .liquidGlass(radius: 22, tint: color, prominence: 0.06)
    }

    private func metaTag(_ text: String, tint: Color) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold, design: .monospaced))
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Capsule().fill(tint.opacity(0.12)))
            .overlay(Capsule().stroke(tint.opacity(0.22), lineWidth: 1))
    }
}
