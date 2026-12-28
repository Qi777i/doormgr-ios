import SwiftUI
import UIKit

/// Add / edit one door. Pure black screen, native glass input wells and a
/// native glass capsule for the primary save action.
struct DoorEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let profile: DoorProfile?

    @State private var name: String
    @State private var baseURL: String
    @State private var token: String
    @State private var doorID: String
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
    }

    private var isEditing: Bool { profile != nil }

    var body: some View {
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

                    Text(isEditing ? "Edit Door" : "Add Door")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .padding(.top, 22)
                        .padding(.leading, 4)

                    Text("This configuration belongs only to this door.")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.secondary)
                        .padding(.top, 6)
                        .padding(.leading, 4)

                    VStack(spacing: 12) {
                        GlassInputBox(title: "NAME", icon: "tag.fill") {
                            TextField("2号门禁", text: $name)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .name)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .baseURL }
                                .editorFieldStyle()
                        }

                        GlassInputBox(title: "BRIDGE URL", icon: "link") {
                            VStack(alignment: .leading, spacing: 7) {
                                TextField("http://192.168.1.20:8787", text: $baseURL)
                                    .keyboardType(.URL)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .focused($focusedField, equals: .baseURL)
                                    .submitLabel(.next)
                                    .onSubmit { focusedField = .token }
                                    .editorFieldStyle()

                                Text("Bridge address reachable from this iPhone, including the port.")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.tertiary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        GlassInputBox(title: "ACCESS TOKEN", icon: "key.fill") {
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
                                        .foregroundStyle(Theme.secondary)
                                        .frame(width: 34, height: 34)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(showToken ? "Hide token" : "Show token")
                            }
                        }

                        GlassInputBox(title: "DOOR ID", icon: "number") {
                            VStack(alignment: .leading, spacing: 7) {
                                TextField("door-1", text: $doorID)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .focused($focusedField, equals: .doorID)
                                    .submitLabel(.done)
                                    .onSubmit { focusedField = nil }
                                    .editorFieldStyle()

                                Text("Must match the ID exposed by the bridge. Demo default: door-1.")
                                    .font(.system(size: 11))
                                    .foregroundStyle(Theme.tertiary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.top, 22)

                    if let validationMessage {
                        errorBanner(validationMessage)
                            .padding(.top, 12)
                    }

                    saveButton
                        .padding(.top, 16)

                    Text("If Name is empty it is saved as “Door N”. The demo bridge uses token demo-token-change-me and door ID door-1.")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.tertiary)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 18)
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar(.hidden, for: .navigationBar)
        .preferredColorScheme(.dark)
    }

    private var saveButton: some View {
        Button {
            save()
        } label: {
            HStack(spacing: 10) {
                Text(isEditing ? "Save Changes" : "Add Door")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.text)

                Spacer(minLength: 8)

                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text.opacity(0.86))
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 56)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Capsule())
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.red)
            Text(message)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.text.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(2)
            Spacer(minLength: 0)
        }
        .padding(14)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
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

        let finalName = trimmedName.isEmpty ? "Door \(store.doors.count + 1)" : trimmedName
        let updated = DoorProfile(
            id: profile?.id ?? UUID(),
            name: finalName,
            baseURL: trimmedBaseURL,
            token: trimmedToken,
            doorID: trimmedDoorID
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

// MARK: - Native glass input well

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
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.secondary)
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(0.75)
                    .foregroundStyle(Theme.secondary)
            }

            content
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private extension View {
    func editorFieldStyle() -> some View {
        self
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(Theme.text)
            .tint(.white)
            .textFieldStyle(.plain)
    }
}
