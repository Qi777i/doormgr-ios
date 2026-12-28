import Foundation

struct DoorSnapshot: Codable, Sendable {
    let id: String?
    let name: String?
    let online: Bool?
    let locked: Bool?
    let state: String?
    let relockInMs: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, online, locked, state
        case relockInMs = "relock_in_ms"
    }
}

private struct DoorEnvelope: Decodable {
    let ok: Bool?
    let action: String?
    let door: DoorSnapshot?
    let error: String?
    let message: String?
}

struct UnlockOutcome: Sendable {
    let doorName: String?
    let relockInMs: Int?
    let httpStatus: Int
    let door: DoorSnapshot?
}

struct DoorStatusOutcome: Sendable {
    let door: DoorSnapshot
    let httpStatus: Int
}

enum DoorServiceError: LocalizedError, Equatable, Sendable {
    case missingBaseURL
    case invalidBaseURL
    case missingToken
    case missingDoorID
    case timeout
    case cannotConnect
    case noInternet
    case atsBlocked
    case cancelled
    case unauthorized(String)
    case doorNotFound(String)
    case rateLimited(String)
    case doorOffline(String)
    case server(Int, String)
    case invalidResponse(String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case .missingBaseURL:
            return "还没有配置桥接地址，请先编辑这个门禁并填写地址"
        case .invalidBaseURL:
            return "桥接地址格式不对，需要以 http:// 或 https:// 开头"
        case .missingToken:
            return "还没有填写访问令牌，请先编辑这个门禁"
        case .missingDoorID:
            return "还没有填写门禁 ID，请先编辑这个门禁"
        case .timeout:
            return "请求超时：请确认电脑或小主机已开机，且手机与桥接服务在同一网络"
        case .cannotConnect:
            return "无法连接桥接服务：请检查地址、端口、防火墙和 Wi‑Fi"
        case .noInternet:
            return "手机当前没有可用网络连接"
        case .atsBlocked:
            return "iOS 阻止了明文 HTTP 请求，请检查本地网络与 ATS 配置"
        case .cancelled:
            return "请求已取消"
        case .unauthorized(let message):
            return "鉴权失败（401）：\(message)"
        case .doorNotFound(let message):
            return "门禁不存在（404）：\(message)"
        case .rateLimited(let message):
            return "操作太频繁（429）：\(message)"
        case .doorOffline(let message):
            return "门禁离线（503）：\(message)"
        case .server(let status, let message):
            return "桥接服务错误（HTTP \(status)）：\(message)"
        case .invalidResponse(let message):
            return "响应格式错误：\(message)"
        case .network(let message):
            return "网络错误：\(message)"
        }
    }
}

struct DoorService: Sendable {
    /// Sends exactly one unlock request. This service intentionally has no
    /// lock method: the real magnetic lock is restored by the controller's
    /// timer or by the hardware after the relay pulse.
    func unlock(baseURL: String, token: String, doorID: String) async throws -> UnlockOutcome {
        let request = try makeRequest(
            baseURL: baseURL,
            token: token,
            doorID: doorID,
            method: "POST",
            suffix: "/unlock",
            body: ["source": "ios"],
            timeout: 8
        )
        let (envelope, status) = try await send(request)
        return UnlockOutcome(
            doorName: envelope.door?.name,
            relockInMs: envelope.door?.relockInMs,
            httpStatus: status,
            door: envelope.door
        )
    }

    /// Reads the current online / locked snapshot for one configured door.
    func fetchStatus(baseURL: String, token: String, doorID: String) async throws -> DoorStatusOutcome {
        let request = try makeRequest(
            baseURL: baseURL,
            token: token,
            doorID: doorID,
            method: "GET",
            suffix: "",
            body: nil,
            timeout: 5
        )
        let (envelope, status) = try await send(request)
        guard let door = envelope.door else {
            throw DoorServiceError.invalidResponse("状态接口没有返回门禁信息")
        }
        return DoorStatusOutcome(door: door, httpStatus: status)
    }

    // MARK: - Request helpers

    private func makeRequest(
        baseURL: String,
        token: String,
        doorID: String,
        method: String,
        suffix: String,
        body: [String: String]?,
        timeout: TimeInterval
    ) throws -> URLRequest {
        let base = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let token = token.trimmingCharacters(in: .whitespacesAndNewlines)
        let doorID = doorID.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !base.isEmpty else { throw DoorServiceError.missingBaseURL }
        guard !token.isEmpty else { throw DoorServiceError.missingToken }
        guard !doorID.isEmpty else { throw DoorServiceError.missingDoorID }

        let url = try endpoint(baseURL: base, doorID: doorID, suffix: suffix)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = timeout
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        return request
    }

    private func endpoint(baseURL: String, doorID: String, suffix: String) throws -> URL {
        guard var components = URLComponents(string: baseURL),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = components.host,
              !host.isEmpty else {
            throw DoorServiceError.invalidBaseURL
        }

        components.query = nil
        components.fragment = nil

        var basePath = components.percentEncodedPath
        while basePath.hasSuffix("/") {
            basePath.removeLast()
        }

        // Door IDs are one path segment. Escape "/" too so an ID can never
        // change which API endpoint is called.
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove(charactersIn: "/")
        let encodedID = doorID.addingPercentEncoding(withAllowedCharacters: allowed) ?? doorID
        components.percentEncodedPath = basePath + "/api/doors/" + encodedID + suffix

        guard let url = components.url else {
            throw DoorServiceError.invalidBaseURL
        }
        return url
    }

    private func send(_ request: URLRequest) async throws -> (DoorEnvelope, Int) {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = request.timeoutInterval
        configuration.timeoutIntervalForResource = 12
        configuration.waitsForConnectivity = false
        let session = URLSession(configuration: configuration)

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw DoorServiceError.invalidResponse("没有收到 HTTP 响应")
            }

            let decoded = try? JSONDecoder().decode(DoorEnvelope.self, from: data)
            let message = decoded?.error ?? decoded?.message ?? "HTTP \(http.statusCode)"

            switch http.statusCode {
            case 200..<300:
                guard let decoded else {
                    throw DoorServiceError.invalidResponse("桥接服务返回内容无法解析")
                }
                guard decoded.ok == true else {
                    throw DoorServiceError.server(
                        http.statusCode,
                        decoded.error ?? decoded.message ?? "桥接服务返回失败"
                    )
                }
                return (decoded, http.statusCode)
            case 401:
                throw DoorServiceError.unauthorized(message)
            case 404:
                throw DoorServiceError.doorNotFound(message)
            case 429:
                throw DoorServiceError.rateLimited(message)
            case 503:
                throw DoorServiceError.doorOffline(message)
            default:
                throw DoorServiceError.server(http.statusCode, message)
            }
        } catch let error as DoorServiceError {
            throw error
        } catch let error as URLError {
            switch error.code {
            case .timedOut:
                throw DoorServiceError.timeout
            case .cannotConnectToHost, .cannotFindHost, .networkConnectionLost, .dnsLookupFailed:
                throw DoorServiceError.cannotConnect
            case .notConnectedToInternet:
                throw DoorServiceError.noInternet
            case .appTransportSecurityRequiresSecureConnection:
                throw DoorServiceError.atsBlocked
            case .cancelled:
                throw DoorServiceError.cancelled
            default:
                throw DoorServiceError.network(error.localizedDescription)
            }
        } catch is CancellationError {
            throw DoorServiceError.cancelled
        } catch {
            throw DoorServiceError.network(error.localizedDescription)
        }
    }
}
