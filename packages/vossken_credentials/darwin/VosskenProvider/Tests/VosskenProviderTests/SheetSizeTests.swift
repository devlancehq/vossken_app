#if os(macOS)
  import SwiftUI
  import XCTest

  @testable import VosskenProvider

  @MainActor
  final class SheetSizeTests: XCTestCase {
    /// The system's sheet can go blank when its size changes while it is open.
    func testKeepsItsSizeInEveryStep() async throws {
      let controller = ProviderViewController()
      let window = NSWindow(contentViewController: controller)
      window.isReleasedWhenClosed = false
      defer { window.close() }
      var asked = 0
      let observation = controller.observe(\.preferredContentSize) { _, _ in asked += 1 }
      defer { observation.invalidate() }

      // Without a vault, the sheet goes from the progress to a failure.
      let model = ProviderModel(
        request: .signIn(SignInRequest(website: "example.com", clientDataHash: Data(), allowed: [])),
        core: nil, host: nil
      ) { _ in }
      controller.show(SheetView(model: model))
      try await assertSize(of: controller)
      await model.start()
      XCTAssertEqual(model.step, .failed(.failed))
      try await assertSize(of: controller)

      XCTAssertEqual(asked, 0)
    }

    private func assertSize(of controller: ProviderViewController) async throws {
      try await Task.sleep(for: .milliseconds(300))
      XCTAssertEqual(controller.view.frame.size, SheetView.size)
      XCTAssertEqual(controller.preferredContentSize, SheetView.size)
      XCTAssertEqual(controller.children.first?.view.frame.size, SheetView.size)
    }
  }
#endif
