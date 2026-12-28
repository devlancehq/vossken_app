#if os(iOS)
  import AVFoundation
  import Flutter
  import UIKit

  /// Asks for the camera if it was never asked for, then shows the scanner.
  /// Errors carry only a code, and nothing is logged.
  public class VosskenScanPlugin: NSObject, FlutterPlugin, ScanHostApi {
    @MainActor private var current: ScanViewController?

    public static func register(with registrar: FlutterPluginRegistrar) {
      ScanHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: VosskenScanPlugin())
    }

    private static func error(_ code: String) -> PigeonError {
      PigeonError(code: code, message: nil, details: nil)
    }

    func scan(texts: ScanTextsMessage) async throws -> String? {
      if await MainActor.run(body: { current != nil }) { throw Self.error("busy") }
      guard AVCaptureDevice.default(for: .video) != nil else { throw Self.error("unavailable") }
      switch AVCaptureDevice.authorizationStatus(for: .video) {
      case .authorized: break
      case .notDetermined:
        guard await AVCaptureDevice.requestAccess(for: .video) else { throw Self.error("denied") }
      default:  // denied, restricted
        throw Self.error("denied")
      }
      let outcome = try await present(texts)
      switch outcome {
      case .text(let text): return text
      case .closed: return nil
      case .failed(let code): throw Self.error(code)
      }
    }

    @MainActor
    private func present(_ texts: ScanTextsMessage) async throws
      -> ScanViewController.Outcome
    {
      guard current == nil else { throw Self.error("busy") }
      guard let top = Self.topController() else { throw Self.error("unavailable") }
      return await withCheckedContinuation { continuation in
        let scanner = ScanViewController(texts: texts) { [weak self] outcome in
          self?.current = nil
          continuation.resume(returning: outcome)
        }
        current = scanner
        top.present(scanner, animated: true)
      }
    }

    func scanScreen() async throws -> [String]? { throw Self.error("unavailable") }

    func scanImage() async throws -> [String]? { throw Self.error("unavailable") }

    func close() throws {
      Task { @MainActor in current?.finish(.closed) }
    }

    @MainActor
    private static func topController() -> UIViewController? {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      let window = scenes.flatMap(\.windows).first { $0.isKeyWindow } ?? scenes.first?.windows.first
      var top = window?.rootViewController
      while let presented = top?.presentedViewController { top = presented }
      return top
    }
  }
#endif
