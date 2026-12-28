import Foundation

struct DoorLog: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let doorID: String
    let doorName: String
    let success: Bool
    let title: String
    let detail: String
    let httpStatus: Int?
    let durationMs: Int?
    /// Which local door card produced this entry. Optional so logs written by
    /// the earlier single-door build still decode cleanly.
    let profileID: UUID?
    /// Bridge host only — never the bearer token or a full URL with secrets.
    let endpointHost: String?

    var exportLine: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let state = success ? "成功" : "失败"
        var line = "\(formatter.string(from: date)) | \(doorName) (\(doorID)) | \(state) | \(title) | \(detail)"
        if let endpointHost, !endpointHost.isEmpty {
            line += " | bridge \(endpointHost)"
        }
        if let httpStatus { line += " | HTTP \(httpStatus)" }
        if let durationMs { line += " | \(durationMs)ms" }
        return line
    }
}

struct AttemptResult: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let success: Bool
    let title: String
    let detail: String
}
