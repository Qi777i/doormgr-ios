import SwiftUI

struct DoorStatusStyle {
    let text: String
    let icon: String
    let color: Color
}

@MainActor
extension AppStore {
    /// Human-readable state shown on a door card and in the detail header.
    /// "已上锁 / 已消磁" are only shown when the bridge returned a snapshot;
    /// the app never pretends it knows the hardware state without one.
    func statusStyle(for profile: DoorProfile) -> DoorStatusStyle {
        let tint = profile.resolvedTint.primary

        if isSending(profile.id) {
            return DoorStatusStyle(text: "正在开锁…", icon: "arrow.triangle.2.circlepath", color: tint)
        }
        if isChecking(profile.id) {
            return DoorStatusStyle(text: "检测中…", icon: "arrow.clockwise", color: tint)
        }
        if let result = lastResult(for: profile.id), !result.success {
            return DoorStatusStyle(text: "上次失败", icon: "xmark.circle.fill", color: Theme.red)
        }
        if statusError(for: profile.id) != nil {
            return DoorStatusStyle(text: "状态未知", icon: "exclamationmark.triangle.fill", color: Theme.amber)
        }
        if let snapshot = snapshot(for: profile.id) {
            if snapshot.online == false {
                return DoorStatusStyle(text: "离线", icon: "wifi.slash", color: Theme.red)
            }
            if snapshot.locked == false {
                return DoorStatusStyle(text: "已消磁", icon: "lock.open.fill", color: Theme.green)
            }
            if snapshot.locked == true {
                return DoorStatusStyle(text: "已上锁", icon: "lock.fill", color: Theme.cyan)
            }
            return DoorStatusStyle(text: "在线", icon: "checkmark.circle.fill", color: Theme.green)
        }
        if let result = lastResult(for: profile.id), result.success {
            return DoorStatusStyle(text: "刚刚已开锁", icon: "checkmark.circle.fill", color: Theme.green)
        }
        if !profile.isConfigured {
            return DoorStatusStyle(text: "待配置", icon: "slider.horizontal.3", color: Theme.amber)
        }
        return DoorStatusStyle(text: "已配置", icon: "checkmark.circle.fill", color: tint)
    }
}
