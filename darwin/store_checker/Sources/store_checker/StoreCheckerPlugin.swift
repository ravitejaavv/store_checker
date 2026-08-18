#if os(iOS)
import Flutter
import UIKit
#elseif os(macOS)
import FlutterMacOS
import Cocoa
#endif

import Foundation

/** StoreCheckerPlugin */
public class StoreCheckerPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #elseif os(macOS)
        let messenger = registrar.messenger
        #endif
        let channel = FlutterMethodChannel(name: "store_checker", binaryMessenger: messenger)
        let instance = StoreCheckerPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        #if os(iOS)
        let isTestFlight = isRunningInTestFlightEnvironment()
        let isAppStore = isRunningInAppStoreEnvironment()
        if isTestFlight {
            result("TestFlight")
        } else if isAppStore {
            result("AppStore")
        } else {
            result("")
        }
        #elseif os(macOS)
        if Bundle.main.isTestFlight {
            result("TestFlight")
        } else if Bundle.main.isAppStore {
            result("AppStore")
        } else {
            result("")
        }
        #endif
    }

    #if os(iOS)
    // MARK: - iOS Implementation

    /// Check whether current app is TestFlight Beta app or not
    func isRunningInTestFlightEnvironment() -> Bool {
        if isSimulator() {
            return false
        } else {
            if isAppStoreReceiptSandbox() && !hasEmbeddedMobileProvision() {
                return true
            } else {
                return false
            }
        }
    }

    /// Check whether current app is App Store build app or not
    func isRunningInAppStoreEnvironment() -> Bool {
        if isSimulator() {
            return false
        } else {
            if isAppStoreReceiptSandbox() || hasEmbeddedMobileProvision() {
                return false
            } else {
                return true
            }
        }
    }

    /// Check whether current app is App is embedded or mobileprovision
    private func hasEmbeddedMobileProvision() -> Bool {
        if let _ = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision") {
            return true
        }
        return false
    }

    /// Check whether current app is App Store receipt sandbox app or not
    private func isAppStoreReceiptSandbox() -> Bool {
        if isSimulator() {
            return false
        } else {
            if let appStoreReceiptURL = Bundle.main.appStoreReceiptURL {
                if appStoreReceiptURL.lastPathComponent == "sandboxReceipt" {
                    return true
                }
            }
            return false
        }
    }

    /// Check current app is running on simulator or not
    private func isSimulator() -> Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
    #endif

    #if os(macOS)
    // MARK: - macOS Implementation
    #endif
}

#if os(macOS)
private extension Bundle {

    /// Returns whether the bundle was installed through the App Store by checking for the presence
    /// of a _MASReceipt folder within the app's package contents.
    var isAppStore: Bool {
        guard let receiptURL = self.appStoreReceiptURL else {
            return false
        }
        let isAppStoreReceiptPresent = FileManager.default.fileExists(atPath: receiptURL.path)
        return isAppStoreReceiptPresent
    }

    /// Returns whether the bundle was signed for TestFlight beta distribution by checking
    /// the existence of a specific extension (marker OID) on the code signing certificate.
    var isTestFlight: Bool {
        var status = noErr

        var code: SecStaticCode?
        status = SecStaticCodeCreateWithPath(bundleURL as CFURL, [], &code)

        guard status == noErr, let code = code else { return false }

        var requirement: SecRequirement?
        status = SecRequirementCreateWithString(
            "anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.25.1]" as CFString,
            [],
            &requirement
        )

        guard status == noErr, let requirement = requirement else { return false }

        status = SecStaticCodeCheckValidity(
            code,
            [],
            requirement
        )

        return status == errSecSuccess
    }
}
#endif
