import Foundation
import UIKit

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var doors: [DoorProfile] = []
    @Published private(set) var logs: [DoorLog] = []

    @Published private(set) var sendingDoorIDs: Set<UUID> = []
    @Published private(set) var checkingDoorIDs: Set<UUID> = []
    @Published private(set) var lastResults: [UUID: AttemptResult] = [:]
    @Published private(set) var snapshots: [UUID: DoorSnapshot] = [:]
    @Published private(set) var statusErrors: [UUID: String] = [:]
    @Published private(set) var lastCheckedAt: [UUID: Date] = [:]

    private let defaults = UserDefaults.standard
    private let service = DoorService()

    private enum Keys {
        static let doors = "doormgr.doors"
        static let logs = "doormgr.logs"

        // Legacy single-door keys (migrated once into the first DoorProfile).
        static let legacyBaseURL = "doormgr.baseURL"
        static let legacyToken = "doormgr.token"
        static let legacyDoorID = "doormgr.doorID"
        static let legacyDoorName = "doormgr.doorName"
    }

    init() {
        if let data = defaults.data(forKey: Keys.doors),
           let decoded = try? JSONDecoder().decode([DoorProfile].self, from: data) {
            doors = decoded
        } else {
            doors = Self.initialDoors(defaults: defaults)
            persistDoors()
        }

        if let data = defaults.data(forKey: Keys.logs),
           let decoded = try? JSONDecoder().decode([DoorLog].self, from: data) {
            logs = decoded
        }
    }

    // MARK: - Door profiles

    func door(with id: UUID) -> DoorProfile? {
        doors.first { $0.id == id }
    }

    var configuredDoorCount: Int {
        doors.filter { $0.isConfigured }.count
    }

    func addDoor(_ profile: DoorProfile) {
        doors.append(profile)
        persistDoors()
    }

    func updateDoor(_ profile: DoorProfile) {
        guard let index = doors.firstIndex(where: { $0.id == profile.id }) else { return }
        doors[index] = profile
        persistDoors()

        // Old status belongs to the old address / token / door ID.
        snapshots[profile.id] = nil
        statusErrors[profile.id] = nil
        lastCheckedAt[profile.id] = nil
        lastResults[profile.id] = nil
    }

    func deleteDoor(_ id: UUID) {
        doors.removeAll { $0.id == id }
        persistDoors()

        snapshots[id] = nil
        statusErrors[id] = nil
        lastCheckedAt[id] = nil
        lastResults[id] = nil
    }

    private static func initialDoors(defaults: UserDefaults) -> [DoorProfile] {
        let legacyKeys = [
            Keys.legacyBaseURL,
            Keys.legacyToken,
            Keys.legacyDoorID,
            Keys.legacyDoorName
        ]
        let hasLegacy = legacyKeys.contains { defaults.object(forKey: $0) != nil }
        guard hasLegacy else {
            return [DoorProfile.starter()]
        }

        let baseURL = defaults.string(forKey: Keys.legacyBaseURL) ?? ""
        let token = defaults.string(forKey: Keys.legacyToken) ?? "demo-token-change-me"
        let doorID = defaults.string(forKey: Keys.legacyDoorID) ?? "door-1"
        let name = defaults.string(forKey: Keys.legacyDoorName) ?? "1号门禁"
        return [
            DoorProfile(
                name: name,
                baseURL: baseURL,
                token: token,
                doorID: doorID
            )
        ]
    }

    private func persistDoors() {
        if let data = try? JSONEncoder().encode(doors) {
            defaults.set(data, forKey: Keys.doors)
        }
    }

    // MARK: - Unlock

    func isSending(_ id: UUID) -> Bool {
        sendingDoorIDs.contains(id)
    }

    func lastResult(for id: UUID) -> AttemptResult? {
        lastResults[id]
    }

    func unlock(_ profile: DoorProfile) {
        let profileID = profile.id
        guard !sendingDoorIDs.contains(profileID) else { return }
        guard let current = door(with: profileID) else { return }

        if let issue = current.configurationIssue {
            lastResults[profileID] = AttemptResult(
                date: Date(),
                success: false,
                title: "开锁失败",
                detail: issue
            )
            return
        }

        sendingDoorIDs.insert(profileID)
        lastResults[profileID] = nil

        let startedAt = Date()
        let startedClock = CFAbsoluteTimeGetCurrent()
        let currentBaseURL = current.trimmedBaseURL
        let currentToken = current.trimmedToken
        let currentDoorID = current.trimmedDoorID

        Task {
            do {
                let outcome = try await service.unlock(
                    baseURL: currentBaseURL,
                    token: currentToken,
                    doorID: currentDoorID
                )
                let durationMs = Int((CFAbsoluteTimeGetCurrent() - startedClock) * 1000)
                let responseName = (outcome.doorName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let displayName = responseName.isEmpty ? current.displayName : responseName

                let detail: String
                if let ms = outcome.relockInMs, ms > 0 {
                    let seconds = max(1, Int((Double(ms) / 1000.0).rounded()))
                    detail = "\(displayName)已消磁，约 \(seconds) 秒后恢复磁吸"
                } else {
                    detail = "\(displayName)已收到开锁指令"
                }

                if let snapshot = outcome.door {
                    snapshots[profileID] = snapshot
                    lastCheckedAt[profileID] = Date()
                    statusErrors[profileID] = nil
                }

                finish(
                    profile: current,
                    success: true,
                    title: "开锁成功",
                    detail: detail,
                    status: outcome.httpStatus,
                    durationMs: durationMs,
                    startedAt: startedAt
                )

                if let ms = outcome.relockInMs, ms > 0 {
                    scheduleStatusRefresh(for: profileID, afterMs: ms)
                }
            } catch {
                let durationMs = Int((CFAbsoluteTimeGetCurrent() - startedClock) * 1000)
                let reason = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                finish(
                    profile: current,
                    success: false,
                    title: "开锁失败",
                    detail: reason,
                    status: (error as? DoorServiceError)?.statusCode,
                    durationMs: durationMs,
                    startedAt: startedAt
                )
            }
        }
    }

    private func finish(
        profile: DoorProfile,
        success: Bool,
        title: String,
        detail: String,
        status: Int?,
        durationMs: Int,
        startedAt: Date
    ) {
        sendingDoorIDs.remove(profile.id)

        let result = AttemptResult(date: Date(), success: success, title: title, detail: detail)
        lastResults[profile.id] = result

        let log = DoorLog(
            id: UUID(),
            date: startedAt,
            doorID: profile.trimmedDoorID,
            doorName: profile.displayName,
            success: success,
            title: title,
            detail: detail,
            httpStatus: status,
            durationMs: durationMs,
            profileID: profile.id,
            endpointHost: profile.trimmedBaseURL.isEmpty ? nil : profile.hostLabel
        )
        logs.insert(log, at: 0)
        if logs.count > 500 {
            logs.removeLast(logs.count - 500)
        }
        persistLogs()

        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(success ? .success : .error)

        NotificationService.shared.notify(
            success: success,
            title: title,
            body: success ? detail : "原因：\(detail)"
        )
    }

    // MARK: - Status refresh (read-only)

    func isChecking(_ id: UUID) -> Bool {
        checkingDoorIDs.contains(id)
    }

    func snapshot(for id: UUID) -> DoorSnapshot? {
        snapshots[id]
    }

    func statusError(for id: UUID) -> String? {
        statusErrors[id]
    }

    func lastChecked(for id: UUID) -> Date? {
        lastCheckedAt[id]
    }

    /// GET /api/doors/{id}. This never sends a lock or unlock command.
    func refreshStatus(_ profile: DoorProfile) {
        let id = profile.id
        guard !checkingDoorIDs.contains(id) else { return }
        guard let current = door(with: id) else { return }

        if let issue = current.configurationIssue {
            statusErrors[id] = issue
            return
        }

        checkingDoorIDs.insert(id)
        statusErrors[id] = nil

        let baseURL = current.trimmedBaseURL
        let token = current.trimmedToken
        let doorID = current.trimmedDoorID

        Task {
            do {
                let outcome = try await service.fetchStatus(
                    baseURL: baseURL,
                    token: token,
                    doorID: doorID
                )
                guard isStillCurrent(id: id, baseURL: baseURL, token: token, doorID: doorID) else {
                    checkingDoorIDs.remove(id)
                    return
                }

                snapshots[id] = outcome.door
                lastCheckedAt[id] = Date()
                statusErrors[id] = nil
                checkingDoorIDs.remove(id)

                if outcome.door.locked == false,
                   let ms = outcome.door.relockInMs,
                   ms > 0 {
                    scheduleStatusRefresh(for: id, afterMs: ms)
                }
            } catch {
                guard isStillCurrent(id: id, baseURL: baseURL, token: token, doorID: doorID) else {
                    checkingDoorIDs.remove(id)
                    return
                }
                let reason = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                statusErrors[id] = reason
                checkingDoorIDs.remove(id)
            }
        }
    }

    /// Refreshes every configured door card from the top-right header control.
    func refreshAllStatuses() {
        for profile in doors where profile.isConfigured {
            refreshStatus(profile)
        }
    }

    private func isStillCurrent(id: UUID, baseURL: String, token: String, doorID: String) -> Bool {
        guard let latest = door(with: id) else { return false }
        return latest.trimmedBaseURL == baseURL
            && latest.trimmedToken == token
            && latest.trimmedDoorID == doorID
    }

    /// After an unlock (or an unlocked status read), read the status once more
    /// when the advertised relock window ends. Read-only; never locks from the
    /// app.
    private func scheduleStatusRefresh(for profileID: UUID, afterMs ms: Int) {
        let delayMs = max(ms, 500) + 450
        let nanoseconds = UInt64(delayMs) * 1_000_000
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: nanoseconds)
            guard let self else { return }
            guard let profile = self.door(with: profileID) else { return }
            self.refreshStatus(profile)
        }
    }

    // MARK: - Logs

    func logs(for profileID: UUID?) -> [DoorLog] {
        guard let profileID else { return logs }
        return logs.filter { $0.profileID == profileID }
    }

    func clearLogs(for profileID: UUID? = nil) {
        if let profileID {
            logs.removeAll { $0.profileID == profileID }
        } else {
            logs.removeAll()
        }
        persistLogs()
    }

    private func persistLogs() {
        if let data = try? JSONEncoder().encode(logs) {
            defaults.set(data, forKey: Keys.logs)
        }
    }
}

private extension DoorServiceError {
    var statusCode: Int? {
        switch self {
        case .unauthorized: return 401
        case .doorNotFound: return 404
        case .rateLimited: return 429
        case .doorOffline: return 503
        case .server(let status, _): return status
        default: return nil
        }
    }
}
