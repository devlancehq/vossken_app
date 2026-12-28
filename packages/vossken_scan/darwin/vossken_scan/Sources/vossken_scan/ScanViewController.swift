#if os(iOS)
  import AVFoundation
  import UIKit

  /// The full-screen scanner. The camera picture is covered while the screen is
  /// recorded or mirrored. Only the first decoded text is handed back.
  final class ScanViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    enum Outcome {
      case text(String)
      case closed
      case failed(String)
    }

    private let texts: ScanTextsMessage
    private var onDone: ((Outcome) -> Void)?

    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.vossken.scan.session")
    private var preview: AVCaptureVideoPreviewLayer?
    private let dim = CAShapeLayer()
    private let corners = CAShapeLayer()
    private let finder = UIView()
    private var finderSide: NSLayoutConstraint?
    private let details = ScanViewController.label("", style: .footnote)
    private let torch = UIButton()
    private var device: AVCaptureDevice?
    private let cover = UIView()
    private var observers: [NSObjectProtocol] = []

    init(texts: ScanTextsMessage, onDone: @escaping (Outcome) -> Void) {
      self.texts = texts
      self.onDone = onDone
      super.init(nibName: nil, bundle: nil)
      modalPresentationStyle = .fullScreen
      isModalInPresentation = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("not used") }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
      super.viewDidLoad()
      view.backgroundColor = .black

      let layer = AVCaptureVideoPreviewLayer(session: session)
      layer.videoGravity = .resizeAspectFill
      view.layer.addSublayer(layer)
      preview = layer
      dim.fillRule = .evenOdd
      dim.fillColor = UIColor(white: 0, alpha: 0.55).cgColor
      view.layer.addSublayer(dim)
      corners.fillColor = nil
      corners.strokeColor = UIColor(red: 1, green: 0.71, blue: 0.58, alpha: 1).cgColor
      corners.lineWidth = 5
      corners.lineCap = .round
      corners.lineJoin = .round
      view.layer.addSublayer(corners)

      let close = UIButton(configuration: .plain(), primaryAction: UIAction { [weak self] _ in
        self?.finish(.closed)
      })
      close.configuration?.title = texts.close
      close.configuration?.baseForegroundColor = .white
      let title = Self.label(texts.title, style: .headline)
      title.accessibilityTraits = .header

      torch.configuration = .plain()
      torch.configuration?.image = UIImage(systemName: "bolt")
      torch.configuration?.baseForegroundColor = .white
      torch.accessibilityLabel = texts.torch
      torch.isHidden = true
      torch.addAction(UIAction { [weak self] _ in self?.toggleTorch() }, for: .touchUpInside)

      details.text = texts.details
      details.textColor = UIColor(white: 1, alpha: 0.7)
      let content = UIStackView(arrangedSubviews: [
        finder, Self.label(texts.hint, style: .body), details,
      ])
      content.axis = .vertical
      content.alignment = .center
      content.spacing = 24

      let instead = UIButton(configuration: .gray(), primaryAction: UIAction { [weak self] _ in
        self?.finish(.closed)
      })
      instead.configuration?.title = texts.instead
      instead.configuration?.image = UIImage(systemName: "keyboard")
      instead.configuration?.imagePadding = 8
      instead.configuration?.baseForegroundColor = .white
      instead.configuration?.baseBackgroundColor = UIColor(white: 0.25, alpha: 0.85)
      instead.configuration?.background.cornerRadius = 12
      instead.configuration?.contentInsets = .init(top: 14, leading: 20, bottom: 14, trailing: 20)

      cover.backgroundColor = .black
      let coverLabel = Self.label(texts.hidden, style: .body)
      coverLabel.translatesAutoresizingMaskIntoConstraints = false
      cover.addSubview(coverLabel)

      for subview in [content, cover, close, title, torch, instead] {
        subview.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subview)
      }
      view.maximumContentSizeCategory = .accessibilityMedium

      let g = view.safeAreaLayoutGuide
      let space = UILayoutGuide()
      view.addLayoutGuide(space)
      let side = finder.widthAnchor.constraint(equalToConstant: 260)
      finderSide = side
      NSLayoutConstraint.activate([
        close.topAnchor.constraint(equalTo: g.topAnchor),
        close.leadingAnchor.constraint(equalTo: g.leadingAnchor, constant: 4),
        close.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
        title.centerYAnchor.constraint(equalTo: close.centerYAnchor),
        title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        torch.centerYAnchor.constraint(equalTo: close.centerYAnchor),
        torch.trailingAnchor.constraint(equalTo: g.trailingAnchor, constant: -4),
        torch.widthAnchor.constraint(greaterThanOrEqualToConstant: 44),
        torch.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),

        space.topAnchor.constraint(equalTo: close.bottomAnchor),
        space.bottomAnchor.constraint(equalTo: instead.topAnchor),
        side,
        finder.heightAnchor.constraint(equalTo: finder.widthAnchor),
        content.centerYAnchor.constraint(equalTo: space.centerYAnchor),
        content.leadingAnchor.constraint(equalTo: g.leadingAnchor, constant: 40),
        content.trailingAnchor.constraint(equalTo: g.trailingAnchor, constant: -40),

        instead.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        instead.leadingAnchor.constraint(greaterThanOrEqualTo: g.leadingAnchor, constant: 16),
        instead.bottomAnchor.constraint(equalTo: g.bottomAnchor, constant: -24),

        cover.topAnchor.constraint(equalTo: view.topAnchor),
        cover.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        cover.leadingAnchor.constraint(equalTo: view.leadingAnchor),
        cover.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        coverLabel.centerYAnchor.constraint(equalTo: cover.centerYAnchor),
        coverLabel.leadingAnchor.constraint(equalTo: cover.leadingAnchor, constant: 24),
        coverLabel.trailingAnchor.constraint(equalTo: cover.trailingAnchor, constant: -24),
      ])

      let center = NotificationCenter.default
      observers.append(
        center.addObserver(
          forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.updateCover() })
      // Device lock (passcode) closes the scanner.
      observers.append(
        center.addObserver(
          forName: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil,
          queue: .main
        ) { [weak self] _ in self?.finish(.closed) })
      updateCover()
      configure()
    }

    override func viewDidLayoutSubviews() {
      super.viewDidLayoutSubviews()
      // Leaves room for the texts on small screens and in landscape.
      let height = view.safeAreaLayoutGuide.layoutFrame.height
      finderSide?.constant = min(260, height * 0.4)
      details.isHidden = height < 480
      view.layoutIfNeeded()

      preview?.frame = view.bounds
      let frame = finder.convert(finder.bounds, to: view)
      let hole = UIBezierPath(rect: view.bounds)
      hole.append(UIBezierPath(rect: frame))
      dim.path = hole.cgPath
      corners.path = Self.corners(of: frame.insetBy(dx: 2.5, dy: 2.5)).cgPath
    }

    private static func corners(of frame: CGRect) -> UIBezierPath {
      let path = UIBezierPath()
      for (corner, x, y) in [
        (CGPoint(x: frame.minX, y: frame.minY), 1.0, 1.0),
        (CGPoint(x: frame.maxX, y: frame.minY), -1.0, 1.0),
        (CGPoint(x: frame.minX, y: frame.maxY), 1.0, -1.0),
        (CGPoint(x: frame.maxX, y: frame.maxY), -1.0, -1.0),
      ] {
        path.move(to: CGPoint(x: corner.x, y: corner.y + 36 * y))
        path.addLine(to: corner)
        path.addLine(to: CGPoint(x: corner.x + 36 * x, y: corner.y))
      }
      return path
    }

    private static func label(_ text: String, style: UIFont.TextStyle) -> UILabel {
      let label = UILabel()
      label.text = text
      label.textColor = .white
      label.numberOfLines = 0
      label.textAlignment = .center
      label.font = .preferredFont(forTextStyle: style)
      label.adjustsFontForContentSizeCategory = true
      return label
    }

    private func toggleTorch() {
      guard let device, (try? device.lockForConfiguration()) != nil else { return }
      let isOn = device.torchMode != .on
      device.torchMode = isOn ? .on : .off
      device.unlockForConfiguration()
      torch.configuration?.image = UIImage(systemName: isOn ? "bolt.fill" : "bolt")
      torch.isSelected = isOn
      torch.configuration?.background.backgroundColor = .clear
    }

    deinit {
      observers.forEach(NotificationCenter.default.removeObserver)
    }

    /// Recorded, mirrored or sent over AirPlay, on any scene (as vossken_shield).
    private static func captured() -> Bool {
      let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
      if #available(iOS 17.0, *) {
        return scenes.contains { $0.traitCollection.sceneCaptureState == .active }
      }
      return scenes.contains { $0.screen.isCaptured }
    }

    private func updateCover() {
      cover.isHidden = !Self.captured()
    }

    private func configure() {
      sessionQueue.async { [weak self] in
        guard let self else { return }
        guard let device = AVCaptureDevice.default(for: .video),
          let input = try? AVCaptureDeviceInput(device: device)
        else {
          DispatchQueue.main.async { self.finish(.failed("unavailable")) }
          return
        }
        let output = AVCaptureMetadataOutput()
        self.session.beginConfiguration()
        guard self.session.canAddInput(input), self.session.canAddOutput(output) else {
          self.session.commitConfiguration()
          DispatchQueue.main.async { self.finish(.failed("failed")) }
          return
        }
        self.session.addInput(input)
        self.session.addOutput(output)
        // QR only; set after the output joined the session (types are known only then).
        guard output.availableMetadataObjectTypes.contains(.qr) else {
          self.session.commitConfiguration()
          DispatchQueue.main.async { self.finish(.failed("failed")) }
          return
        }
        output.metadataObjectTypes = [.qr]
        output.setMetadataObjectsDelegate(self, queue: .main)
        self.session.commitConfiguration()
        self.session.startRunning()
        DispatchQueue.main.async {
          self.device = device
          self.torch.isHidden = !device.hasTorch
        }
      }
    }

    func metadataOutput(
      _ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject],
      from connection: AVCaptureConnection
    ) {
      guard onDone != nil else { return }
      for case let code as AVMetadataMachineReadableCodeObject in objects where code.type == .qr {
        guard let text = code.stringValue else { continue }
        switch ScanFilter.check(text) {
        case .text(let t): finish(.text(t))
        case .tooLarge: finish(.failed("tooLarge"))
        }
        return
      }
    }

    /// First call wins: stops the camera, closes the screen, hands the outcome back.
    func finish(_ outcome: Outcome) {
      guard let done = onDone else { return }
      onDone = nil
      sessionQueue.async { [session] in
        if session.isRunning { session.stopRunning() }
      }
      if presentingViewController != nil {
        dismiss(animated: true)
      }
      done(outcome)
    }
  }
#endif
