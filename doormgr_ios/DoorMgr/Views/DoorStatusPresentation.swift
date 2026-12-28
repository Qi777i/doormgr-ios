import SwiftUI

struct DoorStatusStyle {
    let text: String
    let detail: String
    let icon: String
    let dot: Color
}

@MainActor
extension AppStore {
    /// Monochrome status presentation. Color is limited to the tiny status dot
    /// and icon; the glass surfaces themselves always use the system material.
    func statusStyle(for profile: DoorProfile) -> DoorStatusStyle {
        if isSending(profile.id) {
            return DoorStatusStyle(
                text: "Opening…",
                detail: "Sending one unlock request",
                icon: "arrow.triangle.2.circlepath",
                dot: Theme.orange
            )
        }

        if isChecking(profile.id) {
            return DoorStatusStyle(
                text: "Checking…",
                detail: "Reading bridge status",
                icon: "arrow.clockwise",
                dot: Theme.secondary
            )
        }

        if let result = lastResult(for: profile.id), !result.success {
            return DoorStatusStyle(
                text: "Failed",
                detail: result.detail,
                icon: "xmark.circle.fill",
                dot: Theme.red
            )
        }

        if let error = statusError(for: profile.id) {
            return DoorStatusStyle(
                text: "Offline",
                detail: error,
                icon: "exclamationmark.triangle.fill",
                dot: Theme.red
            )
        }

        if let snapshot = snapshot(for: profile.id) {
            if snapshot.online == false {
                return DoorStatusStyle(
                    text: "Offline",
                    detail: "The bridge reports this door as offline",
                    icon: "wifi.slash",
                    dot: Theme.red
                )
            }

            if snapshot.locked == false {
                let detail: String
                if let ms = snapshot.relockInMs, ms > 0 {
                    let seconds = max(1, Int((Double(ms) / 1000.0).rounded()))
                    detail = "Unlocked · relocks in about \(seconds)s"
                } else {
                    detail = "Unlocked"
                }
                return DoorStatusStyle(
                    text: "Unlocked",
                    detail: detail,
                    icon: "lock.open.fill",
                    dot: Theme.green
                )
            }

            if snapshot.locked == true {
                return DoorStatusStyle(
                    text: "Online",
                    detail: "Online · locked",
                    icon: "lock.fill",
                    dot: Theme.green
                )
            }

            return DoorStatusStyle(
                text: "Online",
                detail: "Online",
                icon: "checkmark.circle.fill",
                dot: Theme.green
            )
        }

        if let result = lastResult(for: profile.id), result.success {
            return DoorStatusStyle(
                text: "Online",
                detail: result.detail,
                icon: "checkmark.circle.fill",
                dot: Theme.green
            )
        }

        if !profile.isConfigured {
            return DoorStatusStyle(
                text: "Not configured",
                detail: profile.configurationIssue ?? "Address, token or door ID is missing",
                icon: "exclamationmark.circle.fill",
                dot: Theme.orange
            )
        }

        return DoorStatusStyle(
            text: "Ready",
            detail: "Configured · tap refresh to read status",
            icon: "checkmark.circle.fill",
            dot: Theme.secondary
        )
    }
}
