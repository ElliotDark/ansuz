import ServiceManagement

/// Start at login, using the system's own login item list. macOS holds the
/// setting, so it also follows changes made in System Settings.
enum LoginItem {
    static var status: SMAppService.Status { SMAppService.mainApp.status }

    static func set(_ on: Bool) throws {
        if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
    }

    static func openSettings() { SMAppService.openSystemSettingsLoginItems() }

    static var describedStatus: String {
        switch status {
        case .enabled: "on"
        case .requiresApproval: "waiting for approval in System Settings"
        case .notRegistered, .notFound: "off"
        @unknown default: "unknown"
        }
    }

    /// `QuadCast --login on|off|status`, for setup from a terminal.
    static func runCommand(_ argument: String) -> Int32 {
        do {
            switch argument {
            case "on": try set(true)
            case "off": try set(false)
            case "status": break
            default:
                print("use: --login on|off|status")
                return 2
            }
        } catch {
            print("error: \(error.localizedDescription)")
            return 1
        }
        print("start at login: \(describedStatus)")
        return 0
    }
}
