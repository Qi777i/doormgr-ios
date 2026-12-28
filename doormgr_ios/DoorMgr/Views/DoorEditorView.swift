import SwiftUI
import UIKit

/// Add / edit one door card. Every field here belongs only to this profile;
/// there is no global bridge address any more.
struct DoorEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let profile: DoorProfile?

    @State private var name: String
    @State private var baseURL: String
    @State private var token: String
    @State private var doorID: String
    @State private var tint: GlassTint
    @State private var showToken = false
    @State private var validationMessage: String?
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case name
        case baseURL
        case token
        case doorID
    }

    init(profile: DoorProfile?) {
        self.profile = profile
        _name = State(initialValue: profile?.name ?? "")
        _baseURL = State(initialValue: profile?.baseURL ?? "")
        _token = State(initialValue: profile?.token ?? "")
        _doorID = State(initialValue: profile?.doorID ?? "")
        _tint = State(initialValue: profile?.resolvedTint ?? .ocean)
    }

    private var isEditing: Bool { profile != nil }

    var body: some View {
        ZStack {
            LiquidBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    topBar
                    heading
                    formCard
                    tintCard

                    if let validationMessage {
                        errorBanner(validationMessage)
                    }

                    saveButton
                    footerNote
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 38)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar(.hidden, for: .navigationBar)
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
                    tint: tint.primary,
                    radius: 16,
                    minHeight: 46,
                    horizontalPadding: 0,
                    fillWidth: false
                )
            )
            .accessibilityLabel("取消")

            Spacer(minLength: 4)

            Text("门禁配置")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text)

            Spacer(minLength: 4)

            Color.clear
                .frame(width: 46, height: 46)
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(isEditing ? "EDIT DOOR" : "NEW DOOR")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.55)
                .foregroundStyle(tint.primary.opacity(0.96))

            Text(isEditing ? "编辑门禁配置" : "添加另一个门禁")
                .font(.system(size: 27, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text)

            Text("地址、令牌和门禁 ID 只属于这张卡片，可以随时回来修改。")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Form

    private var formCard: some View {
        VStack(spacing: 12) {
            GlassInputBox(title: "显示名称", icon: "tag.fill") {
                TextField("例如：2号门禁 / 宿舍门 / 实验室门", text: $name)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .baseURL }
                    .editorFieldStyle()
            }

            GlassInputBox(title: "桥接地址", icon: "link") {
                VStack(alignment: .leading, spacing: 6) {
                    TextField("http://192.168.1.20:8787", text: $baseURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .baseURL)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .token }
                        .editorFieldStyle()

                    Text("电脑、树莓派或小主机上的 DoorMgr Bridge 地址，带端口。")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(Theme.dim)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            GlassInputBox(title: "访问令牌", icon: "key.fill") {
                HStack(spacing: 8) {
                    Group {
                        if showToken {
                            TextField("demo-token-change-me", text: $token)
                        } else {
                            SecureField("demo-token-change-me", text: $token)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .token)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .doorID }
                    .editorFieldStyle()

                    Button {
                        showToken.toggle()
                    } label: {
                        Image(systemName: showToken ? "eye.slash.fill" : "eye.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                            .frame(width: 32, height: 32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(showToken ? "隐藏令牌" : "显示令牌")
                }
            }

            GlassInputBox(title: "门禁 ID", icon: "number") {
                VStack(alignment: .leading, spacing: 6) {
                    TextField("door-1", text: $doorID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .doorID)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }
                        .editorFieldStyle()

                    Text("必须和桥接服务 / 门禁控制器中的 ID 一致。演示后端默认 door-1。")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(Theme.dim)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .liquidGlass(radius: 28, tint: tint.primary, prominence: 0.10)
    }

    private var tintCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("卡片色调")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.35)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Text("\(tint.title)玻璃")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(tint.primary)
            }

            HStack(spacing: 12) {
                ForEach(GlassTint.allCases) { option in
                    Button {
                        tint = option
                        let generator = UISelectionFeedbackGenerator()
                        generator.selectionChanged()
                    } label: {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(option.gradient)
                            .frame(width: 44, height: 44)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.38), Color.clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(
                                        Color.white.opacity(tint == option ? 0.96 : 0.22),
                                        lineWidth: tint == option ? 2 : 1
                                    )
                            )
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(Color.white)
                                    .opacity(tint == option ? 1 : 0)
                            )
                            .shadow(
                                color: option.primary.opacity(tint == option ? 0.58 : 0.15),
                                radius: tint == option ? 12 : 5,
                                x: 0,
                                y: 5
                            )
                            .scaleEffect(tint == option ? 1.05 : 1.0)
                            .animation(.spring(response: 0.30, dampingFraction: 0.72), value: tint)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(option.title)玻璃")
                }

                Spacer(minLength: 0)
            }
        }
        .padding(16)
        .liquidGlass(radius: 24, tint: tint.primary, prominence: 0.08)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.red)
            Text(message)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(Theme.text.opacity(0.94))
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(2)
            Spacer(minLength: 0)
        }
        .padding(14)
        .liquidGlass(radius: 20, tint: Theme.red, prominence: 0.12)
    }

    private var saveButton: some View {
        Button {
            save()
        } label: {
            HStack(spacing: 11) {
                Image(systemName: isEditing ? "checkmark.circle.fill" : "plus.circle.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Theme.text)

                Text(isEditing ? "保存修改" : "添加这张门禁卡片")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)

                Spacer(minLength: 8)

                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.text.opacity(0.90))
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 58)
        }
        .buttonStyle(
            GlassPressStyle(
                tint: tint.primary,
                radius: 24,
                prominence: 0.52,
                minHeight: 58,
                horizontalPadding: 0
            )
        )
    }

    private var footerNote: some View {
        Text("保存后这张卡片会出现在首页。若暂时不填名称，会自动命名为“门禁 N”。\n演示后端默认令牌是 demo-token-change-me，默认门禁 ID 是 door-1。")
            .font(.system(size: 11.3))
            .foregroundStyle(Theme.dim)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .padding(.horizontal, 8)
            .padding(.top, 2)
    }

    // MARK: - Save / validation

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedBaseURL: String {
        baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedToken: String {
        token.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedDoorID: String {
        doorID.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func validationError() -> String? {
        if trimmedBaseURL.isEmpty {
            return "请填写桥接地址，例如 http://192.168.1.20:8787。"
        }

        guard let components = URLComponents(string: trimmedBaseURL),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = components.host,
              !host.isEmpty else {
            return "桥接地址格式不正确：需要以 http:// 或 https:// 开头，并包含主机名和端口。"
        }

        if trimmedToken.isEmpty {
            return "请填写访问令牌。演示后端默认是 demo-token-change-me。"
        }

        if trimmedDoorID.isEmpty {
            return "请填写门禁 ID。演示后端默认是 door-1。"
        }

        return nil
    }

    private func save() {
        focusedField = nil

        if let error = validationError() {
            validationMessage = error
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
            return
        }

        validationMessage = nil

        let finalName = trimmedName.isEmpty ? "门禁 \(store.doors.count + 1)" : trimmedName
        let updated = DoorProfile(
            id: profile?.id ?? UUID(),
            name: finalName,
            baseURL: trimmedBaseURL,
            token: trimmedToken,
            doorID: trimmedDoorID,
            tint: tint
        )

        if isEditing {
            store.updateDoor(updated)
        } else {
            store.addDoor(updated)
        }

        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        dismiss()
    }
}

// MARK: - Input container

private struct GlassInputBox<Content: View>: View {
    let title: String
    let icon: String
    let content: Content

    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(Theme.cyan)
                Text(title)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.85)
                    .foregroundStyle(Theme.muted)
            }

            content
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .fill(Color.white.opacity(0.055))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

private extension View {
    func editorFieldStyle() -> some View {
        self
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(Theme.text)
            .tint(Theme.cyan)
            .textFieldStyle(.plain)
    }
}
