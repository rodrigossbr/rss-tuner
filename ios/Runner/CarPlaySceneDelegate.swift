import CarPlay
import Flutter
import UIKit

/// Native Apple CarPlay Audio Scene Delegate for RSS Tuner.
/// Requires the `com.apple.developer.carplay-audio` entitlement approved by Apple.
@available(iOS 14.0, *)
class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
  private var interfaceController: CPInterfaceController?
  private var channel: FlutterMethodChannel?
  private var stations: [[String: Any]] = []

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didConnect interfaceController: CPInterfaceController
  ) {
    self.interfaceController = interfaceController

    if let appDelegate = UIApplication.shared.delegate as? FlutterAppDelegate,
       let controller = appDelegate.window?.rootViewController as? FlutterViewController {
      let methodChannel = FlutterMethodChannel(
        name: "dev.rodrigossbr.rss_tuner/carplay",
        binaryMessenger: controller.binaryMessenger
      )
      methodChannel.setMethodCallHandler { [weak self] call, result in
        if call.method == "syncStations",
           let args = call.arguments as? [String: Any],
           let list = args["stations"] as? [[String: Any]] {
          self?.stations = list
          self?.renderRootTemplate()
          result(nil)
          return
        }
        result(FlutterMethodNotImplemented)
      }
      self.channel = methodChannel
    }

    renderRootTemplate()
  }

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didDisconnectInterfaceController interfaceController: CPInterfaceController
  ) {
    self.interfaceController = nil
    self.channel?.setMethodCallHandler(nil)
    self.channel = nil
  }

  private func renderRootTemplate() {
    let items: [CPListItem] = stations.map { entry in
      let id = entry["id"] as? String ?? ""
      let title = entry["title"] as? String ?? "Rádio FM"
      let subtitle = entry["subtitle"] as? String ?? ""
      let item = CPListItem(text: title, detailText: subtitle)
      item.handler = { [weak self] _, completion in
        self?.channel?.invokeMethod("selectStation", arguments: id)
        self?.interfaceController?.pushTemplate(CPNowPlayingTemplate.shared, animated: true, completion: nil)
        completion()
      }
      return item
    }

    let section = CPListSection(items: items, header: "Região Sul (RS • SC • PR)", sectionIndexTitle: nil)
    let listTemplate = CPListTemplate(title: "RSS Tuner", sections: [section])
    interfaceController?.setRootTemplate(listTemplate, animated: true, completion: nil)
  }
}
