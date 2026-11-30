import Foundation
import LocalAuthentication

final class BiometricService {

    enum BiometricType {
        case faceID, touchID, none
    }

    var availableBiometric: BiometricType {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        switch context.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .none
        }
    }

    /// True when the device can check its owner at all: Face ID, Touch ID or, failing those, the
    /// passcode (on a Mac, the login password). False only when no passcode is set.
    var canAuthenticate: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    /// The lock follows the person's setting. It must not switch itself off when biometrics are
    /// temporarily unavailable (locked out after failed tries, permission denied, a closed MacBook lid):
    /// `authenticate()` falls back to the passcode then. Only a device with no passcode at all can't
    /// lock, since nothing could unlock it.
    var isEnabled: Bool {
        get {
            guard UserDefaults.standard.bool(forKey: "biometricLockEnabled") else { return false }
            return canAuthenticate
        }
        set { UserDefaults.standard.set(newValue, forKey: "biometricLockEnabled") }
    }

    func authenticate() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Use Passcode"

        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Unlock Haven to access your notes"
            )
        } catch {
            // Fall back to device passcode
            do {
                return try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Unlock Haven to access your notes"
                )
            } catch {
                return false
            }
        }
    }
}
