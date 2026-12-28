import Foundation

/// One independently configurable door.
///
/// Every profile owns its bridge address, bearer token and door identifier, so
/// the same phone can talk to several bridges or several doors behind one
/// bridge without editing a global setting back and forth.
struct DoorProfile: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var baseURL: String
    var token: String
    var doorID: String
    var tint: GlassTint?

    init(
        id: UUID = UUID(),
        name: String,
        baseURL: String,
        token: String,
        doorID: String,
        tint: GlassTint = .ocean
    ) {
        self.id = id
        self.name = name
        self.baseURL = baseURL
        self.token = token
        self.doorID = doorID
        self.tint = tint
    }

    var resolvedTint: GlassTint {
        tint ?? .ocean
    }

    var displayName: String {
        let value = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? "未命名门禁" : value
    }

    var trimmedBaseURL: String {
        baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedToken: String {
        token.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedDoorID: String {
        doorID.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Host and port shown on cards. Never includes credentials or a token.
    var hostLabel: String {
        guard let components = URLComponents(string: trimmedBaseURL),
              let host = components.host,
              !host.isEmpty else {
            return trimmedBaseURL.isEmpty ? "未填写地址" : trimmedBaseURL
        }
        if let port = components.port {
            return "\(host):\(port)"
        }
        return host
    }

    var isConfigured: Bool {
        configurationIssue == nil
    }

    var configurationIssue: String? {
        let url = trimmedBaseURL
        if url.isEmpty {
            return "还没有填写桥接地址"
        }
        guard let components = URLComponents(string: url),
              let scheme = components.scheme?.lowercased(),
              (scheme == "http" || scheme == "https"),
              let host = components.host,
              !host.isEmpty else {
            return "桥接地址需要以 http:// 或 https:// 开头，并包含主机名"
        }
        if trimmedToken.isEmpty {
            return "还没有填写访问令牌"
        }
        if trimmedDoorID.isEmpty {
            return "还没有填写门禁 ID"
        }
        return nil
    }

    /// A starter card that works with the bundled mock bridge once the user
    /// fills in the computer's LAN address.
    static func starter() -> DoorProfile {
        DoorProfile(
            name: "1号门禁",
            baseURL: "",
            token: "demo-token-change-me",
            doorID: "door-1",
            tint: .ocean
        )
    }
}
