#if os(iOS)
  import Flutter
  import UIKit
  import UniformTypeIdentifiers
#elseif os(macOS)
  import FlutterMacOS
  import AppKit
#endif
import Foundation

/// File pickers on iOS and macOS, one at a time. Copies get a fixed name, never
/// the picked file's own. A file read in place keeps its security-scoped access
/// from `beginRead` to `endRead`. Errors carry only a code, and nothing is
/// logged.
public class VosskenFilesPlugin: NSObject, FlutterPlugin, FilesHostApi {
  private var busy = false

  /// The one picked export: an opaque handle → its URL (never sent to Dart), and whether its
  /// security-scoped access is running.
  private struct PickedFile {
    let handle: String
    let url: URL
    var accessing = false
  }
  private var export: PickedFile?
  private let exportLock = NSLock()
  private let busyLock = NSLock()
  #if os(iOS)
    private var pickerDelegate: PickerDelegate?
  #endif

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    FilesHostApiSetup.setUp(binaryMessenger: messenger, api: VosskenFilesPlugin())
  }

  private static func error(_ code: String) -> PigeonError {
    PigeonError(code: code, message: nil, details: nil)
  }

  private func begin() throws {
    busyLock.lock()
    defer { busyLock.unlock() }
    if busy { throw Self.error("busy") }
    busy = true
  }

  private func end() {
    busyLock.lock()
    busy = false
    busyLock.unlock()
  }

  // MARK: - Save a copy

  func saveCopy(sourcePath: String, suggestedName: String, mimeType: String) async throws -> Bool {
    let source = URL(fileURLWithPath: sourcePath)
    guard FileManager.default.fileExists(atPath: source.path) else { throw Self.error("failed") }
    let name = FileCopy.safeName(suggestedName)
    try begin()
    defer { end() }
    #if os(iOS)
      // The exported file keeps its file name, so export a temporary copy named [name] if needed.
      var exported = source
      var tempDirectory: URL?
      defer { if let d = tempDirectory { try? FileManager.default.removeItem(at: d) } }
      if source.lastPathComponent != name {
        let dir = FileManager.default.temporaryDirectory
          .appendingPathComponent(UUID().uuidString, isDirectory: true)
        do {
          try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
          tempDirectory = dir
          exported = dir.appendingPathComponent(name)
          try FileManager.default.copyItem(at: source, to: exported)
        } catch {
          throw Self.error("failed")
        }
      }
      return try await exportPicked(exported)
    #else
      guard let target = await chooseSaveTarget(name: name) else { return false }
      do {
        try FileCopy.copy(from: source, to: target, maxBytes: .max)
      } catch {
        throw Self.error("failed")
      }
      return true
    #endif
  }

  // MARK: - Pick a copy

  func pickCopy(destinationDirectory: String, maxBytes: Int64) async throws
    -> PickedCopyMessage?
  {
    // Checked before any UI: a bad call never shows a picker.
    var isDirectory: ObjCBool = false
    guard maxBytes > 0,
      FileManager.default.fileExists(atPath: destinationDirectory, isDirectory: &isDirectory),
      isDirectory.boolValue
    else { throw Self.error("failed") }
    try begin()
    defer { end() }
    #if os(iOS)
      guard let picked = try await pickToOpen() else { return nil }
      // The system's copy (our tmp / Inbox): removed once ours exists, or on failure.
      defer { try? FileManager.default.removeItem(at: picked) }
    #else
      guard let picked = await chooseOpenFile() else { return nil }
    #endif
    let scoped = picked.startAccessingSecurityScopedResource()
    defer { if scoped { picked.stopAccessingSecurityScopedResource() } }
    do {
      let copy = try FileCopy.copyIn(
        from: picked, directory: URL(fileURLWithPath: destinationDirectory, isDirectory: true),
        maxBytes: maxBytes)
      return PickedCopyMessage(path: copy.path, name: picked.lastPathComponent)
    } catch let e as FileCopyError {
      throw Self.error(e.code)
    } catch {
      throw Self.error("failed")
    }
  }

  // MARK: - Import from other apps: read in place

  func pickInPlace() async throws -> PickedFileMessage? {
    try begin()
    defer { end() }
    #if os(iOS)
      guard let url = try await pickToOpenInPlace() else { return nil }
    #else
      guard let url = await chooseOpenFile() else { return nil }
    #endif
    let handle = UUID().uuidString
    exportLock.withLock {
      stopAccess()
      export = PickedFile(handle: handle, url: url)
    }
    return PickedFileMessage(handle: handle, name: url.lastPathComponent, canDelete: true)
  }

  func beginRead(handle: String) async throws -> String {
    try exportLock.withLock {
      guard var file = export, file.handle == handle else { throw Self.error("failed") }
      if !file.accessing {
        file.accessing = file.url.startAccessingSecurityScopedResource()
      }
      export = file
      return file.url.path
    }
  }

  func endRead(handle: String) throws {
    exportLock.withLock {
      guard export?.handle == handle else { return }
      stopAccess()
    }
  }

  func delete(handle: String) async throws -> Bool {
    let url: URL = try exportLock.withLock {
      guard let file = export, file.handle == handle else { throw Self.error("failed") }
      return file.url
    }
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    var deleted = false
    var coordinationError: NSError?
    NSFileCoordinator(filePresenter: nil).coordinate(
      writingItemAt: url, options: .forDeleting, error: &coordinationError
    ) { target in
      deleted = (try? FileManager.default.removeItem(at: target)) != nil
    }
    return deleted && coordinationError == nil
  }

  func release(handle: String) throws {
    exportLock.withLock {
      guard export?.handle == handle else { return }
      stopAccess()
      export = nil
    }
  }

  /// Ends the running security-scoped access. Call inside exportLock.
  private func stopAccess() {
    if let file = export, file.accessing {
      file.url.stopAccessingSecurityScopedResource()
      export?.accessing = false
    }
  }

  // MARK: - Presenting (main thread only)

  #if os(iOS)
    /// Exports [file] as a copy → `true` = saved, `false` = cancelled.
    @MainActor
    private func exportPicked(_ file: URL) async throws -> Bool {
      let picker = UIDocumentPickerViewController(forExporting: [file], asCopy: true)
      return try await present(picker) != nil
    }

    /// One picked file (the system's copy in our tmp), `nil` = cancelled.
    @MainActor
    private func pickToOpen() async throws -> URL? {
      let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
      picker.allowsMultipleSelection = false
      return try await present(picker)?.first
    }

    /// One picked file, opened in place (security-scoped URL), `nil` = cancelled.
    @MainActor
    private func pickToOpenInPlace() async throws -> URL? {
      let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: false)
      picker.allowsMultipleSelection = false
      return try await present(picker)?.first
    }

    /// Presents [picker] → the picked URLs, `nil` = cancelled (button or swipe down).
    @MainActor
    private func present(_ picker: UIDocumentPickerViewController) async throws -> [URL]? {
      guard let presenter = Self.topViewController() else { throw Self.error("unavailable") }
      let urls = await withCheckedContinuation { (continuation: CheckedContinuation<[URL]?, Never>) in
        let delegate = PickerDelegate(continuation)
        pickerDelegate = delegate
        picker.delegate = delegate
        picker.presentationController?.delegate = delegate
        presenter.present(picker, animated: true)
      }
      pickerDelegate = nil
      return urls
    }

    @MainActor
    private static func topViewController() -> UIViewController? {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      let window =
        scenes.first { $0.activationState == .foregroundActive }?.windows.first { $0.isKeyWindow }
        ?? scenes.flatMap(\.windows).first { $0.isKeyWindow }
      var top = window?.rootViewController
      while let presented = top?.presentedViewController { top = presented }
      return top
    }
  #else
    /// Where to save, `nil` = cancelled.
    @MainActor
    private func chooseSaveTarget(name: String) async -> URL? {
      let panel = NSSavePanel()
      panel.nameFieldStringValue = name
      panel.canCreateDirectories = true
      panel.isExtensionHidden = false
      guard await run(panel) == .OK else { return nil }
      return panel.url
    }

    /// The picked file, `nil` = cancelled.
    @MainActor
    private func chooseOpenFile() async -> URL? {
      let panel = NSOpenPanel()
      panel.canChooseFiles = true
      panel.canChooseDirectories = false
      panel.allowsMultipleSelection = false
      guard await run(panel) == .OK else { return nil }
      return panel.url
    }

    @MainActor
    private func run(_ panel: NSSavePanel) async -> NSApplication.ModalResponse {
      guard let window = NSApp.keyWindow ?? NSApp.mainWindow else { return panel.runModal() }
      return await withCheckedContinuation { continuation in
        panel.beginSheetModal(for: window) { continuation.resume(returning: $0) }
      }
    }
  #endif
}

#if os(iOS)
  /// Resumes exactly once: picked, cancelled, or swiped away.
  private final class PickerDelegate: NSObject, UIDocumentPickerDelegate,
    UIAdaptivePresentationControllerDelegate
  {
    private var continuation: CheckedContinuation<[URL]?, Never>?

    init(_ continuation: CheckedContinuation<[URL]?, Never>) {
      self.continuation = continuation
    }

    private func finish(_ urls: [URL]?) {
      continuation?.resume(returning: urls)
      continuation = nil
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
      finish(urls)
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) { finish(nil) }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
      finish(nil)
    }
  }
#endif
