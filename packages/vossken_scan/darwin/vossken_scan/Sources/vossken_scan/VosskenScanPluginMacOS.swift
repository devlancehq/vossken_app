#if os(macOS)
  import AppKit
  import FlutterMacOS
  import ScreenCaptureKit
  import UniformTypeIdentifiers
  import Vision

  /// Finds QR codes in a window, on a screen or in an image the user picks.
  /// Pictures stay in memory. Errors carry only a code, and nothing is logged.
  public class VosskenScanPlugin: NSObject, FlutterPlugin, ScanHostApi {
    @MainActor private var cancel: (() -> Void)?

    public static func register(with registrar: FlutterPluginRegistrar) {
      ScanHostApiSetup.setUp(binaryMessenger: registrar.messenger, api: VosskenScanPlugin())
    }

    private static func error(_ code: String) -> PigeonError {
      PigeonError(code: code, message: nil, details: nil)
    }

    func scan(texts: ScanTextsMessage) async throws -> String? { throw Self.error("unavailable") }

    @MainActor
    func scanScreen() async throws -> [String]? {
      guard cancel == nil else { throw Self.error("busy") }
      guard #available(macOS 14.0, *) else { throw Self.error("screenUnavailable") }
      let picker = ScreenPicker()
      cancel = { picker.finish(.success(nil)) }
      defer {
        cancel = nil
        picker.stop()
      }
      do {
        guard let filter = try await picker.pick() else { return nil }
        let configuration = SCStreamConfiguration()
        let scale = CGFloat(filter.pointPixelScale)
        configuration.width = Int(filter.contentRect.width * scale)
        configuration.height = Int(filter.contentRect.height * scale)
        configuration.showsCursor = false
        let image = try await SCScreenshotManager.captureImage(
          contentFilter: filter, configuration: configuration)
        return try await Self.texts(in: VNImageRequestHandler(cgImage: image))
      } catch {
        throw Self.error("failed")
      }
    }

    @MainActor
    func scanImage() async throws -> [String]? {
      guard cancel == nil else { throw Self.error("busy") }
      let panel = NSOpenPanel()
      panel.allowedContentTypes = [.image]
      panel.allowsMultipleSelection = false
      cancel = { panel.cancel(nil) }
      defer { cancel = nil }
      let response: NSApplication.ModalResponse
      if let window = NSApp.keyWindow ?? NSApp.mainWindow {
        response = await panel.beginSheetModal(for: window)
      } else {
        response = await panel.begin()
      }
      guard response == .OK, let url = panel.url else { return nil }
      let scoped = url.startAccessingSecurityScopedResource()
      defer { if scoped { url.stopAccessingSecurityScopedResource() } }
      do {
        return try await Self.texts(in: VNImageRequestHandler(url: url))
      } catch {
        throw Self.error("failed")
      }
    }

    func close() throws {
      Task { @MainActor in cancel?() }
    }

    private static func texts(in handler: VNImageRequestHandler) async throws -> [String] {
      try await Task.detached {
        let request = VNDetectBarcodesRequest()
        request.symbologies = [.qr]
        try handler.perform([request])
        return (request.results ?? []).compactMap(\.payloadStringValue)
      }.value
    }
  }

  /// The system's picker. The app only gets to see what the user picks, so it
  /// needs no permission to record the screen.
  @available(macOS 14.0, *)
  @MainActor
  private final class ScreenPicker: NSObject, SCContentSharingPickerObserver {
    private var continuation: CheckedContinuation<SCContentFilter?, Error>?

    func pick() async throws -> SCContentFilter? {
      try await withCheckedThrowingContinuation { continuation in
        self.continuation = continuation
        let picker = SCContentSharingPicker.shared
        var configuration = SCContentSharingPickerConfiguration()
        configuration.allowedPickerModes = [.singleWindow, .singleDisplay]
        if let id = Bundle.main.bundleIdentifier { configuration.excludedBundleIDs = [id] }
        picker.defaultConfiguration = configuration
        picker.add(self)
        picker.isActive = true
        picker.present()
      }
    }

    /// Only the first call counts.
    func finish(_ result: Result<SCContentFilter?, Error>) {
      continuation?.resume(with: result)
      continuation = nil
    }

    /// After the picture was taken: the filter only works while the picker is
    /// active.
    func stop() {
      let picker = SCContentSharingPicker.shared
      picker.remove(self)
      picker.isActive = false
    }

    nonisolated func contentSharingPicker(
      _ picker: SCContentSharingPicker, didCancelFor stream: SCStream?
    ) {
      Task { @MainActor in finish(.success(nil)) }
    }

    nonisolated func contentSharingPicker(
      _ picker: SCContentSharingPicker, didUpdateWith filter: SCContentFilter,
      for stream: SCStream?
    ) {
      Task { @MainActor in finish(.success(filter)) }
    }

    nonisolated func contentSharingPickerStartDidFailWithError(_ error: any Error) {
      Task { @MainActor in finish(.failure(error)) }
    }
  }
#endif
