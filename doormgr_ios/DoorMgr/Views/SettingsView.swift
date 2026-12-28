import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var editorRoute: DoorEditorRoute?
    @State private var pendingDelete: DoorProfile?

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        header
                        summaryCard
                        doorSection
                        addButton
                        noteCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 38)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $editorRoute) { route in
                DoorEditorView(profile: route.profile).environmentObject(store)
            }
            .confirmationDialog(
                "删除这个门禁？",
                isPresented: Binding(
                    get: { pendingDelete != nil },
                    set: { if !$0 { pendingDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: pendingDelete
            ) { profile in
                Button("删除“\(profile.displayName)”", role: .destructive) {
                    store.deleteDoor(profile.id)
                    pendingDelete = nil
                }
                Button("取消", role: .cancel) {
                    pendingDelete = nil
                }
            } message: { _ in
                Text("只删除本机上的这个门禁配置；已有开锁日志会保留。不会向真实门禁发送任何指令。")
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("CONFIGURATION")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.55)
                    .foregroundStyle(Theme.cyan.opacity(0.92))

                Text("门禁管理")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)

                Text("每个门禁独立保存地址、令牌和门禁 ID")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 6)

            Button("完成") {
                dismiss()
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: Theme.accent,
                    radius: 18,
                    prominence: 0.22,
                    minHeight: 44,
                    horizontalPadding: 16,
                    fillWidth: false
                )
            )
        }
    }

    private var summaryCard: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.cyan.opacity(0.18))
                    .frame(width: 48, height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.22), lineWidth: 1)
                    )
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Theme.cyan)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(store.doors.count) 个门禁 · \(store.configuredDoorCount) 个已就绪")
                    .font(.system(size: 14.5, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text("点任意一行编辑；用右侧垃圾桶删除。")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(15)
        .liquidGlass(radius: 24, tint: Theme.cyan, prominence: 0.08)
    }

    // MARK: - Door rows

    private var doorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("全部门禁")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.35)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Text("\(store.doors.count)")
                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                    .foregroundStyle(Theme.dim)
            }
            .padding(.horizontal, 3)

            if store.doors.isEmpty {
                VStack(spacing: 9) {
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(Theme.dim)
                    Text("还没有门禁配置")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Text("点下面的“添加门禁”创建第一张卡片。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .liquidGlass(radius: 26, tint: Theme.accent, prominence: 0.08)
            } else {
                LazyVStack(spacing: 11) {
                    ForEach(store.doors) { profile in
                        doorRow(profile)
                    }
                }
            }
        }
    }

    private func doorRow(_ profile: DoorProfile) -> some View {
        let tint = profile.resolvedTint
        let status = store.statusStyle(for: profile)
        let sending = store.isSending(profile.id)

        return HStack(spacing: 8) {
            Button {
                editorRoute = DoorEditorRoute(profile: profile)
            } label: {
                HStack(spacing: 11) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(tint.gradient)
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.32), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: "lock.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.white)
                    }
                    .frame(width: 44, height: 44)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .stroke(Color.white.opacity(0.42), lineWidth: 1)
                    )

                    VStack(alignment: .leading, spacing: 3) {
                        Text(profile.displayName)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.text)
                            .lineLimit(1)
                        Text(profile.hostLabel)
                            .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }

                    Spacer(minLength: 5)

                    GlassBadge(text: status.text, icon: status.icon, tint: status.color)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("编辑\(profile.displayName)")

            Button(role: .destructive) {
                pendingDelete = profile
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.red.opacity(0.92))
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.red.opacity(0.10)))
                    .overlay(Circle().stroke(Theme.red.opacity(0.22), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(sending)
            .opacity(sending ? 0.38 : 1.0)
            .accessibilityLabel("删除\(profile.displayName)")
        }
        .padding(14)
        .liquidGlass(radius: 24, tint: tint.primary, prominence: 0.08)
    }

    private var addButton: some View {
        Button {
            editorRoute = DoorEditorRoute(profile: nil)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Theme.cyan.opacity(0.18))
                        .frame(width: 42, height: 42)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.white.opacity(0.22), lineWidth: 1)
                        )
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Theme.cyan)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("添加门禁")
                        .font(.system(size: 15.5, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.text)
                    Text("再配一个地址，或同一个地址下的另一个门禁 ID")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }

                Spacer(minLength: 6)

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Theme.cyan.opacity(0.90))
            }
            .padding(.horizontal, 15)
            .frame(minHeight: 68)
        }
        .buttonStyle(
            GlassPressStyle(
                tint: Theme.cyan,
                radius: 24,
                prominence: 0.18,
                minHeight: 68,
                horizontalPadding: 0
            )
        )
    }

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.accent2)
                Text("多个门禁怎么用")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(Theme.text)
            }

            Text("同一个桥接服务下有多个门禁：给每张卡片填同一个地址和令牌，但填不同的门禁 ID。\n不同房间 / 楼层 / 网关有不同地址：每张卡片分别填各自的地址和令牌。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.muted)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            Divider()
                .background(Color.white.opacity(0.10))

            Text("“开锁”只发送一次 POST /api/doors/{id}/unlock；“刷新状态”只发送 GET /api/doors/{id}。App 没有上锁按钮。\n令牌保存在本机应用沙盒的偏好设置中，这个管理页只显示是否已保存。")
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.dim)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(17)
        .liquidGlass(radius: 26, tint: Theme.accent2, prominence: 0.06)
    }
}

private struct DoorEditorRoute: Identifiable {
    let id = UUID()
    let profile: DoorProfile?
}
