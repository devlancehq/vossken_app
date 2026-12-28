#if os(macOS)
  import SwiftUI
  import XCTest

  @testable import VosskenProvider

  @MainActor
  private protocol SizedContent { var contentHeight: CGFloat { get } }

  extension NSHostingController: SizedContent {
    fileprivate var contentHeight: CGFloat {
      sizeThatFits(in: NSSize(width: SheetView.width, height: 10_000)).height
    }
  }

  @MainActor
  final class SheetSizeTests: XCTestCase {
    func testWindowFollowsTheContent() async throws {
      let (controller, window) = open()
      defer { window.close() }
      let model = model()
      controller.show(SheetView(model: model))

      let working = try await height(of: controller)
      await model.start()
      let failed = try await height(of: controller)

      XCTAssertNotEqual(working, failed)
    }

    func testAsksForTheSizeOnceAndAfterTheLayout() async throws {
      let (controller, window) = open()
      defer { window.close() }
      let opened = controller.preferredContentSize
      var asked = 0
      let observation = controller.observe(\.preferredContentSize) { _, _ in asked += 1 }
      defer { observation.invalidate() }

      controller.show(SheetView(model: model()))
      window.layoutIfNeeded()
      XCTAssertEqual(controller.preferredContentSize, opened)

      _ = try await height(of: controller)
      XCTAssertNotEqual(controller.preferredContentSize, opened)
      XCTAssertEqual(asked, 1)
    }

    /// The controller owns the window, as in the system's sheet.
    private func open() -> (ProviderViewController, NSWindow) {
      let controller = ProviderViewController()
      let window = NSWindow(contentViewController: controller)
      window.isReleasedWhenClosed = false
      return (controller, window)
    }

    /// Without a vault, the sheet goes from the progress to a failure.
    private func model() -> ProviderModel {
      ProviderModel(
        request: .signIn(SignInRequest(website: "example.com", clientDataHash: Data(), allowed: [])),
        core: nil, host: nil
      ) { _ in }
    }

    /// The height once it has settled. The window, its content and what the
    /// system is asked for must agree.
    private func height(of controller: ProviderViewController) async throws -> CGFloat {
      try await Task.sleep(for: .milliseconds(300))
      let content = try XCTUnwrap(controller.children.first as? any SizedContent)
      let height = content.contentHeight
      XCTAssertGreaterThan(height, 0)
      XCTAssertEqual(controller.view.frame.height, height, accuracy: 1)
      XCTAssertEqual(controller.preferredContentSize.height, height, accuracy: 1)
      return height
    }
  }
#endif
