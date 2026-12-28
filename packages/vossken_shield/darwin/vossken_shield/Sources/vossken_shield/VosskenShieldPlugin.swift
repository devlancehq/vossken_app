#if os(iOS)
  import Flutter
  import UIKit
#elseif os(macOS)
  import FlutterMacOS
  import AppKit
#endif
import Foundation

/// The clipboard's change count tells whether it still holds our value, since
/// reading it would show the paste prompt on iOS. On macOS the value is marked
/// with `org.nspasteboard.ConcealedType`, which many clipboard managers skip.
///
/// iOS reports a device lock only while the app runs and a passcode is set.
/// Entering the background starts a short background task so a lock right after
/// it is still heard.
public class VosskenShieldPlugin: NSObject, FlutterPlugin, ShieldHostApi {
  private let events: ShieldFlutterApi
  /// changeCount right after our last copy; nil = nothing of ours is on the pasteboard.
  private var ourChangeCount: Int?
  private var secureScreen = false
  private var privacyCover = false
  private var lastCaptured: Bool?
  private var observers: [NSObjectProtocol] = []
  #if os(macOS)
    private var workspaceObservers: [NSObjectProtocol] = []
    private var lockObservers: [NSObjectProtocol] = []
  #endif

  #if os(iOS)
    private static let coverTag = 0x5653_4B4E  // "VSKN"
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private let captureScenes = NSHashTable<UIWindowScene>.weakObjects()
  #endif

  init(events: ShieldFlutterApi) {
    self.events = events
    super.init()
    observe()
  }

  deinit {
    observers.forEach(NotificationCenter.default.removeObserver)
    #if os(macOS)
      workspaceObservers.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
      lockObservers.forEach(DistributedNotificationCenter.default().removeObserver)
    #endif
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    let instance = VosskenShieldPlugin(events: ShieldFlutterApi(binaryMessenger: messenger))
    ShieldHostApiSetup.setUp(binaryMessenger: messenger, api: instance)
  }

  private func failed() -> PigeonError { PigeonError(code: "failed", message: nil, details: nil) }

  // MARK: - Clipboard

  /// KNOWN LIMIT: the pasteboard needs a String; it can't be wiped.
  /// Only iOS can expire a copied item; macOS ignores `expirySeconds`.
  func copySensitive(value: FlutterStandardTypedData, expirySeconds: Int64?) throws {
    guard let text = String(data: value.data, encoding: .utf8) else { throw failed() }
    #if os(iOS)
      let pb = UIPasteboard.general
      var options: [UIPasteboard.OptionsKey: Any] = [.localOnly: true]
      if let expirySeconds {
        options[.expirationDate] = Date().addingTimeInterval(TimeInterval(expirySeconds))
      }
      pb.setItems([[UIPasteboard.typeAutomatic: text]], options: options)
      ourChangeCount = pb.changeCount
    #else
      let pb = NSPasteboard.general
      // This Mac only: no Universal Clipboard / Handoff to other devices (macOS 12+).
      if #available(macOS 12.0, *) {
        pb.prepareForNewContents(with: .currentHostOnly)
      } else {
        pb.clearContents()
      }
      let concealed = NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")
      pb.declareTypes([.string, concealed], owner: nil)
      guard pb.setString(text, forType: .string), pb.setString("", forType: concealed) else {
        pb.clearContents()
        throw failed()
      }
      ourChangeCount = pb.changeCount
    #endif
  }

  func clearClipboardIfOurs() throws {
    clearIfOurs()
  }

  private func clearIfOurs() {
    guard let ours = ourChangeCount else { return }
    ourChangeCount = nil
    #if os(iOS)
      let pb = UIPasteboard.general
      if pb.changeCount == ours { pb.items = [] }
    #else
      let pb = NSPasteboard.general
      if pb.changeCount == ours { pb.clearContents() }
    #endif
  }

  // MARK: - Screen capture

  func setSecureScreen(enabled: Bool) throws {
    secureScreen = enabled
    #if os(macOS)
      applySharingType()
    #endif
  }

  func isScreenCaptured() throws -> Bool {
    #if os(iOS)
      return Self.captured()
    #else
      return false
    #endif
  }

  #if os(iOS)
    /// Recorded, mirrored or sent over AirPlay, on any foreground scene.
    private static func captured() -> Bool {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      if #available(iOS 17.0, *) {
        return scenes.contains { $0.traitCollection.sceneCaptureState == .active }
      }
      return scenes.contains { $0.screen.isCaptured }
    }

    private func reportCapture() {
      let now = Self.captured()
      guard now != lastCaptured else { return }
      lastCaptured = now
      Task { @MainActor [events] in try? await events.onScreenCaptureChanged(captured: now) }
    }

    /// From iOS 17 on, each scene reports its own capture state.
    private func watchCapture(of scene: UIScene?) {
      guard #available(iOS 17.0, *), let scene = scene as? UIWindowScene,
        !captureScenes.contains(scene)
      else { return }
      captureScenes.add(scene)
      MainActor.assumeIsolated {
        _ = scene.registerForTraitChanges([UITraitSceneCaptureState.self]) {
          [weak self] (_: UIWindowScene, _) in
          self?.reportCapture()
        }
      }
    }
  #endif

  private func reportSystemLocked() {
    Task { @MainActor [events] in try? await events.onSystemLocked() }
  }

  #if os(iOS)
    /// Keeps the app running briefly in the background so a device lock is still reported.
    private func beginBackgroundTask() {
      guard backgroundTask == .invalid else { return }
      backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
        self?.endBackgroundTask()
      }
    }

    private func endBackgroundTask() {
      guard backgroundTask != .invalid else { return }
      UIApplication.shared.endBackgroundTask(backgroundTask)
      backgroundTask = .invalid
    }
  #endif

  #if os(macOS)

    private func applySharingType() {
      for w in NSApp.windows { w.sharingType = secureScreen ? .none : .readOnly }
    }
  #endif

  func privacyCoverBlocksCapture() throws -> Bool { false }

  // MARK: - Privacy cover

  func setPrivacyCover(enabled: Bool) throws {
    privacyCover = enabled
    #if os(iOS)
      if !enabled { Self.removeCovers() }
    #endif
  }

  #if os(iOS)
    private static func windows() -> [UIWindow] {
      UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    }

    private static func addCovers() {
      for w in windows() where w.viewWithTag(coverTag) == nil {
        let cover = UIView(frame: w.bounds)
        cover.tag = coverTag
        cover.backgroundColor = .systemBackground
        cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        w.addSubview(cover)
      }
    }

    private static func removeCovers() {
      for w in windows() { w.viewWithTag(coverTag)?.removeFromSuperview() }
    }
  #endif

  // MARK: - Notifications

  private func observe() {
    let nc = NotificationCenter.default
    #if os(iOS)
      UIApplication.shared.connectedScenes.forEach(watchCapture)
      observers.append(
        nc.addObserver(forName: UIScene.willConnectNotification, object: nil, queue: .main) {
          [weak self] note in
          self?.watchCapture(of: note.object as? UIScene)
        })
      observers.append(
        nc.addObserver(
          forName: UIScene.willDeactivateNotification, object: nil, queue: .main
        ) { [weak self] _ in
          if self?.privacyCover == true { Self.addCovers() }
        })
      observers.append(
        nc.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: .main) {
          [weak self] note in
          Self.removeCovers()
          self?.watchCapture(of: note.object as? UIScene)
          self?.reportCapture()
        })
      observers.append(
        nc.addObserver(
          forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
          self?.reportCapture()
        })
      observers.append(
        nc.addObserver(
          forName: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil,
          queue: .main
        ) { [weak self] _ in
          self?.reportSystemLocked()
          // Give Dart's lock a moment to run before iOS may suspend the app.
          DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self?.endBackgroundTask() }
        })
      observers.append(
        nc.addObserver(
          forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
          self?.beginBackgroundTask()
        })
      observers.append(
        nc.addObserver(
          forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
          self?.endBackgroundTask()
        })
    #else
      // New windows (sheets, panels) get the current sharing type too.
      observers.append(
        nc.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: .main) {
          [weak self] _ in
          self?.applySharingType()
        })
      let report: (Notification) -> Void = { [weak self] _ in self?.reportSystemLocked() }
      let ws = NSWorkspace.shared.notificationCenter
      for name in [NSWorkspace.willSleepNotification, NSWorkspace.screensDidSleepNotification] {
        workspaceObservers.append(
          ws.addObserver(forName: name, object: nil, queue: .main, using: report))
      }
      lockObservers.append(
        DistributedNotificationCenter.default().addObserver(
          forName: NSNotification.Name("com.apple.screenIsLocked"), object: nil, queue: .main,
          using: report))
    #endif
  }
}
