import Cocoa
import FlutterMacOS
import window_manager
import LaunchAtLogin
import Sparkle

class MainFlutterWindow: NSWindow {
    private lazy var updateController: SPUStandardUpdaterController? = {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String,
              let keyData = Data(base64Encoded: key),
              keyData.count == 32 else {
            return nil
        }
        return SPUStandardUpdaterController(
            startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil
        )
    }()

    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)
        
        FlutterMethodChannel(
            name: "launch_at_startup", binaryMessenger: flutterViewController.engine.binaryMessenger
        )
        .setMethodCallHandler { (_ call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "launchAtStartupIsEnabled":
                result(LaunchAtLogin.isEnabled)
            case "launchAtStartupSetEnabled":
                if let arguments = call.arguments as? [String: Any] {
                    LaunchAtLogin.isEnabled = arguments["setEnabledValue"] as! Bool
                }
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        FlutterMethodChannel(
            name: "bfclash/macos_update", binaryMessenger: flutterViewController.engine.binaryMessenger
        ).setMethodCallHandler { [weak self] call, result in
            guard call.method == "checkForUpdates" || call.method == "checkInBackground" else {
                result(FlutterMethodNotImplemented)
                return
            }
            guard let controller = self?.updateController else {
                result(false)
                return
            }
            if call.method == "checkForUpdates" {
                controller.checkForUpdates(nil)
            } else if controller.updater.canCheckForUpdates {
                controller.updater.checkForUpdatesInBackground()
            }
            result(true)
        }

        RegisterGeneratedPlugins(registry: flutterViewController)
        super.awakeFromNib()
    }
    override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
        super.order(place, relativeTo: otherWin)
        hiddenWindowAtLaunch()
    }
}
