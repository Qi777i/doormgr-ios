import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSettings = false
    @State private var showLogs = false
    @State private var showAddDoor = false

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        overviewStrip
                        doorList
                        addDoorButton
                        logEntry
                        footerNote
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 38)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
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

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Theme.cyan)
                        .frame(width: 6, height: 6)
                        .shadow(color: Theme.cyan.opacity(0.9), radius: 4)
                    Text("DOORS · LIQUID GLASS")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.35)
                        .foregroundStyle(Theme.cyan.opacity(0.94))
                }

                Text("我的门禁")
                    .font(.system(size: 31, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)

                Text("点开一张卡片，再选择要执行的操作")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 6)

            HStack(spacing: 9) {
                logsButton
                settingsButton
            }
        }
    }

    private var logsButton: some View {
        Button {
            showLogs = true
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 46, height: 46)

                if !store.logs.isEmpty {
                    Circle()
                        .fill(Theme.green)
                        .frame(width: 8, height: 8)
                        .offset(x: -8, y: 8)
                        .shadow(color: Theme.green.opacity(0.8), radius: 4)
                }
            }
        }
        .buttonStyle(
            GlassPressStyle(
                tint: Theme.accent,
                radius: 16,
                minHeight: 46,
                horizontalPadding: 0,
                fillWidth: false
            )
        )
        .accessibilityLabel("开锁日志")
    }

    private var settingsButton: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 17, weight: .semibold))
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
        .accessibilityLabel("门禁管理")
    }

    // MARK: - Summary

    private var overviewStrip: some View {
        HStack(spacing: 8) {
            GlassBadge(
                text: "\(store.doors.count) 个门禁",
                icon: "square.stack.3d.up.fill",
                tint: Theme.cyan
            )
            GlassBadge(
                text: "\(store.configuredDoorCount) 个已配置",
                icon: "checkmark.seal.fill",
                tint: store.configuredDoorCount > 0 ? Theme.green : Theme.muted
            )
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
    }

    // MARK: - Door cards

    @ViewBuilder
    private var doorList: some View {
        if store.doors.isEmpty {
            emptyState
        } else {
            LazyVStack(spacing: 14) {
                ForEach(store.doors) { profile in
                    NavigationLink {
                        DoorDetailView(profileID: profile.id)
                    } label: {
                        DoorCard(profile: profile)
                    }
                    .buttonStyle(GlassCardPressStyle())
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.accent.opacity(0.18))
                    .frame(width: 68, height: 68)
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(Theme.cyan)
            }

            Text("还没有门禁")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text)

            Text("添加第一个门禁，给每个地址单独保存配置。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)

            Button {
                showAddDoor = true
            } label: {
                Label("添加门禁", systemImage: "plus.circle.fill")
            }
            .buttonStyle(
                GlassPressStyle(
                    tint: Theme.accent,
                    radius: 22,
                    prominence: 0.26,
                    minHeight: 50,
                    fillWidth: false
                )
            )
            .padding(.top, 3)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .padding(.horizontal, 20)
        .liquidGlass(radius: 30, tint: Theme.accent, prominence: 0.12)
    }

    private var addDoorButton: some View {
        Button {
            showAddDoor = true
        } label: {
            HStack(spacing: 13) {
                ZStack {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .fill(Theme.cyan.opacity(0.18))
                        .frame(width: 46, height: 46)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .stroke(Color.white.opacity(0.24), lineWidth: 1)
                        )
                    Image(systemName: "plus")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(Theme.cyan)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("添加门禁")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.text)
                    Text("为另一个地址或门禁 ID 单独配置")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Theme.cyan.opacity(0.9))
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 72)
        }
        .buttonStyle(
            GlassPressStyle(
                tint: Theme.cyan,
                radius: 26,
                prominence: 0.18,
                minHeight: 72,
                horizontalPadding: 0
            )
        )
        .accessibilityLabel("添加门禁")
    }

    // MARK: - Logs entry / footer

    private var logEntry: some View {
        Button {
            showLogs = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(Theme.accent2.opacity(0.20))
                        .frame(width: 42, height: 42)
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.accent2)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("开锁日志")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text)

                    if let latest = store.logs.first {
                        Text("共 \(store.logs.count) 条 · \(latest.doorName) · \(latest.title)")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(latest.success ? Theme.muted : Theme.red.opacity(0.92))
                            .lineLimit(1)
                    } else {
                        Text("暂无记录，开锁后自动写入")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 6)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Theme.dim)
            }
            .padding(.horizontal, 15)
            .frame(minHeight: 68)
        }
        .buttonStyle(
            GlassPressStyle(
                tint: Theme.accent2,
                radius: 24,
                prominence: 0.07,
                minHeight: 68,
                horizontalPadding: 0
            )
        )
        .accessibilityLabel("打开开锁日志")
    }

    private var footerNote: some View {
        Text("点开一张门禁卡片，才会看到开锁、刷新状态、复制地址等操作。\nApp 只发送一次开锁请求，不提供上锁按钮；恢复磁吸由门禁硬件或控制器延时完成。")
            .font(.system(size: 11.5))
            .foregroundStyle(Theme.dim)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 8)
            .padding(.top, 4)
    }
}

// MARK: - Rectangular glass door card

private struct DoorCard: View {
    @EnvironmentObject private var store: AppStore
    let profile: DoorProfile

    private var tint: GlassTint { profile.resolvedTint }
    private var status: DoorStatusStyle { store.statusStyle(for: profile) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 13) {
                ZStack {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .fill(tint.gradient)
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.36), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "lock.fill")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                .frame(width: 52, height: 52)
                .overlay(
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .stroke(Color.white.opacity(0.50), lineWidth: 1)
                )
                .shadow(color: tint.primary.opacity(0.45), radius: 14, x: 0, y: 7)

                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.displayName)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)

                    Text(profile.hostLabel)
                        .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 8)

                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.075))
                        .frame(width: 34, height: 34)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.text.opacity(0.82))
                }
            }

            HStack(spacing: 8) {
                GlassBadge(text: status.text, icon: status.icon, tint: status.color)

                Spacer(minLength: 6)

                Text(profile.trimmedDoorID.isEmpty ? "ID 未填" : profile.trimmedDoorID)
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
        }
        .padding(18)
        .background(alignment: .topTrailing) {
            ZStack {
                Circle()
                    .fill(tint.secondary.opacity(0.25))
                    .frame(width: 140, height: 140)
                    .blur(radius: 24)
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    .frame(width: 88, height: 88)
                    .offset(x: -14, y: 22)
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 34, height: 34)
                    .offset(x: -34, y: 36)
            }
            .frame(width: 180, height: 180)
            .offset(x: 54, y: -72)
            .allowsHitTesting(false)
        }
        .liquidGlass(radius: 30, tint: tint.primary, prominence: 0.12)
        .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }
}
