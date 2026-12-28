import SwiftUI
import UIKit

/// Second-level screen. The home list only holds rectangular door cards; all
/// controls for a door appear here after tapping its card.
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
            LiquidBackground()

            if let profile {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        topBar(profile)
                        heroCard(profile)

                        if let result = store.lastResult(for: profileID) {
                            resultBanner(result)
                        }

                        actionSection(profile)
                        infoCard(profile)
                        footerNote(profile)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 38)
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

    // MARK: - Top bar

    private func topBar(_ profile: DoorProfile) -> some View {
        let tint = profile.resolvedTint.primary

        return HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: tint,
                    radius: 16,
                    minHeight: 46,
                    horizontalPadding: 0,
                    fillWidth: false
                )
            )
            .accessibilityLabel("返回门禁列表")

            Spacer(minLength: 4)

            VStack(spacing: 2) {
                Text("门禁详情")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)
                Text(profile.displayName)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button {
                showEditor = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 46, height: 46)
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: profile.resolvedTint.secondary,
                    radius: 16,
                    minHeight: 46,
                    horizontalPadding: 0,
                    fillWidth: false
                )
            )
            .accessibilityLabel("编辑门禁")
        }
    }

    // MARK: - Hero card

    private func heroCard(_ profile: DoorProfile) -> some View {
        let tint = profile.resolvedTint
        let status = store.statusStyle(for: profile)

        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(tint.gradient)
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.40), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                .frame(width: 62, height: 62)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.52), lineWidth: 1)
                )
                .shadow(color: tint.primary.opacity(0.52), radius: 18, x: 0, y: 9)

                Spacer(minLength: 10)

                GlassBadge(text: status.text, icon: status.icon, tint: status.color)
                    .padding(.top, 4)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(profile.displayName)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.80)

                Text(profile.hostLabel)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            HStack(spacing: 8) {
                infoCapsule(
                    icon: "number",
                    text: profile.trimmedDoorID.isEmpty ? "未填门禁 ID" : profile.trimmedDoorID,
                    tint: tint.primary
                )

                if profile.trimmedToken.isEmpty {
                    infoCapsule(icon: "key.fill", text: "令牌缺失", tint: Theme.amber)
                } else {
                    infoCapsule(icon: "key.fill", text: "令牌已保存", tint: Theme.green)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(alignment: .topTrailing) {
            ZStack {
                Circle()
                    .fill(tint.secondary.opacity(0.30))
                    .frame(width: 180, height: 180)
                    .blur(radius: 30)
                Circle()
                    .stroke(Color.white.opacity(0.13), lineWidth: 1)
                    .frame(width: 112, height: 112)
                    .offset(x: -18, y: 34)
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 42, height: 42)
                    .offset(x: -42, y: 48)
            }
            .frame(width: 230, height: 230)
            .offset(x: 64, y: -98)
            .allowsHitTesting(false)
        }
        .liquidGlass(radius: 32, tint: tint.primary, prominence: 0.18)
    }

    private func infoCapsule(icon: String, text: String, tint: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(tint)
            Text(text)
                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.white.opacity(0.06)))
        .overlay(Capsule().stroke(Color.white.opacity(0.11), lineWidth: 1))
    }

    // MARK: - Result

    private func resultBanner(_ result: AttemptResult) -> some View {
        let color = result.success ? Theme.green : Theme.red

        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 5) {
                Text(result.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text(result.detail)
                    .font(.system(size: 13))
                    .foregroundStyle(result.success ? Theme.muted : Color(red: 1.0, green: 0.78, blue: 0.82))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .liquidGlass(radius: 24, tint: color, prominence: result.success ? 0.10 : 0.16)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Actions

    private func actionSection(_ profile: DoorProfile) -> some View {
        let tint = profile.resolvedTint
        let sending = store.isSending(profileID)
        let checking = store.isChecking(profileID)

        return VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("操作")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.muted)

                Spacer()

                Text(profile.isConfigured ? "已就绪" : "先补全配置")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(profile.isConfigured ? Theme.green : Theme.amber)
            }
            .padding(.horizontal, 3)

            if !profile.isConfigured, let issue = profile.configurationIssue {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.amber)
                    Text(issue)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Theme.text.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(14)
                .liquidGlass(radius: 20, tint: Theme.amber, prominence: 0.10)
            }

            unlockButton(profile, tint: tint.primary, sending: sending)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                secondaryAction(
                    icon: checking ? "arrow.triangle.2.circlepath" : "arrow.clockwise",
                    title: checking ? "读取中…" : "刷新状态",
                    subtitle: "在线 / 磁吸",
                    tint: Theme.cyan
                ) {
                    store.refreshStatus(profile)
                }
                .disabled(checking || sending)

                secondaryAction(
                    icon: copied ? "checkmark.circle.fill" : "doc.on.doc.fill",
                    title: copied ? "已复制" : "复制地址",
                    subtitle: "桥接地址",
                    tint: Theme.accent
                ) {
                    copyAddress(profile)
                }
                .disabled(profile.trimmedBaseURL.isEmpty)

                secondaryAction(
                    icon: "clock.arrow.circlepath",
                    title: "门禁日志",
                    subtitle: "只看这个门禁",
                    tint: Theme.accent2
                ) {
                    showLogs = true
                }

                secondaryAction(
                    icon: "slider.horizontal.3",
                    title: "编辑配置",
                    subtitle: "地址 / 令牌 / ID",
                    tint: tint.secondary
                ) {
                    showEditor = true
                }
            }

            Text("点“开锁”只会发送一次请求。这里没有上锁按钮；恢复磁吸由门禁控制器或继电器的延时完成。")
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.dim)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 3)
        }
    }

    private func unlockButton(_ profile: DoorProfile, tint: Color, sending: Bool) -> some View {
        Button {
            store.unlock(profile)
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 50, height: 50)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.30), lineWidth: 1)
                        )

                    if sending {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                    } else {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Color.white)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(sending ? "正在开锁…" : "开锁")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.text)
                    Text(sending ? "已发送请求，等待桥接服务响应" : "点一下，发送一次消磁开锁请求")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.text.opacity(0.74))
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if !sending {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.text.opacity(0.90))
                }
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 82)
        }
        .buttonStyle(
            GlassPressStyle(
                tint: tint,
                radius: 27,
                prominence: 0.64,
                minHeight: 82,
                horizontalPadding: 0
            )
        )
        .disabled(sending || !profile.isConfigured)
        .accessibilityLabel("开锁 \(profile.displayName)")
    }

    private func secondaryAction(
        icon: String,
        title: String,
        subtitle: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(tint.opacity(0.18))
                        .frame(width: 36, height: 36)
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(tint.opacity(0.30), lineWidth: 1)
                        )
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(tint)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Text(subtitle)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(13)
        }
        .buttonStyle(
            GlassPressStyle(
                tint: tint,
                radius: 22,
                prominence: 0.08,
                minHeight: 108,
                horizontalPadding: 0
            )
        )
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

    // MARK: - Connection info

    private func infoCard(_ profile: DoorProfile) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("连接信息")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.muted)
                Spacer()
                if let checked = store.lastChecked(for: profileID) {
                    Text("检测于 \(checked.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(Theme.dim)
                }
            }

            infoRow(
                label: "桥接地址",
                value: profile.trimmedBaseURL.isEmpty ? "未填写" : profile.trimmedBaseURL,
                monospaced: true
           )

            infoRow(
                label: "门禁 ID",
                value: profile.trimmedDoorID.isEmpty ? "未填写" : profile.trimmedDoorID,
                monospaced: true
            )

            infoRow(
                label: "访问令牌",
                value: profile.trimmedToken.isEmpty ? "未填写" : "••••••••••••（已保存在本机）",
                monospaced: false
            )

            if let error = store.statusError(for: profileID) {
                VStack(alignment: .leading, spacing: 5) {
                    Label("状态读取失败", systemImage: "exclamationmark.triangle.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.amber)
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Theme.amber.opacity(0.09))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.amber.opacity(0.24), lineWidth: 1)
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .liquidGlass(radius: 26, tint: profile.resolvedTint.primary, prominence: 0.06)
    }

    private func infoRow(label: String, value: String, monospaced: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 10.5, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(Theme.dim)
            Text(value)
                .font(.system(size: 13, weight: .medium, design: monospaced ? .monospaced : .default))
                .foregroundStyle(Theme.text.opacity(0.92))
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func footerNote(_ profile: DoorProfile) -> some View {
        Text("“刷新状态”只发送 GET /api/doors/{id}；“开锁”才发送一次 POST /api/doors/{id}/unlock。\n\(profile.displayName) 的地址、令牌和门禁 ID 只保存在这台手机上。")
            .font(.system(size: 11.5))
            .foregroundStyle(Theme.dim)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 8)
            .padding(.top, 2)
    }

    // MARK: - Deleted state

    private var missingView: some View {
        VStack(spacing: 14) {
            Image(systemName: "trash")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Theme.muted)
            Text("这个门禁已被删除")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text)
            Text("返回列表添加或选择其它门禁。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.muted)
            Button("返回门禁列表") {
                dismiss()
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: Theme.accent,
                    radius: 22,
                    prominence: 0.24,
                    minHeight: 50,
                    fillWidth: false
                )
            )
            .padding(.top, 4)
        }
        .padding(28)
        .liquidGlass(radius: 30, tint: Theme.accent, prominence: 0.10)
        .padding(.horizontal, 28)
    }
}
