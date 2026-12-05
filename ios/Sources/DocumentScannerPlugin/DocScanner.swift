// swiftlint:disable file_length type_name function_body_length
import CoreImage
import UIKit
import VisionKit

private protocol SimulatorDocumentScannerViewControllerDelegate: AnyObject {
    func simulatorDocumentScannerViewControllerDidCancel(_ controller: SimulatorDocumentScannerViewController)
    func simulatorDocumentScannerViewController(
        _ controller: SimulatorDocumentScannerViewController,
        didFinishWith images: [UIImage]
    )
}

private final class SimulatorDocumentScannerViewController: UIViewController {
    private let sampleImages: [UIImage]
    private weak var delegate: SimulatorDocumentScannerViewControllerDelegate?
    private let previewImageView = UIImageView()

    init(sampleImages: [UIImage], delegate: SimulatorDocumentScannerViewControllerDelegate) {
        self.sampleImages = sampleImages
        self.delegate = delegate
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Simulator VisionKit Scanner"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7
        titleLabel.accessibilityIdentifier = "simulator-scanner-title"

        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Deterministic native harness for Maestro. Devices still use VisionKit."
        subtitleLabel.font = .systemFont(ofSize: 15, weight: .medium)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        previewImageView.image = sampleImages.first
        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.contentMode = .scaleAspectFit
        previewImageView.layer.cornerRadius = 20
        previewImageView.layer.masksToBounds = true
        previewImageView.layer.borderWidth = 1
        previewImageView.backgroundColor = UIColor.secondarySystemBackground

        let summaryLabel = UILabel()
        summaryLabel.translatesAutoresizingMaskIntoConstraints = false
        summaryLabel.text = "\(sampleImages.count) sample page\(sampleImages.count == 1 ? "" : "s") ready"
        summaryLabel.font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.textAlignment = .center

        let cancelButton = UIButton(type: .system)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.setTitle("Cancel Scan", for: .normal)
        cancelButton.accessibilityIdentifier = "simulator-scanner-cancel-button"
        cancelButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        cancelButton.backgroundColor = .secondarySystemBackground
        cancelButton.layer.cornerRadius = 16
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        let useSampleButton = UIButton(type: .system)
        useSampleButton.translatesAutoresizingMaskIntoConstraints = false
        useSampleButton.setTitle("Use Sample Scan", for: .normal)
        useSampleButton.accessibilityIdentifier = "simulator-scanner-use-sample-button"
        useSampleButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        useSampleButton.setTitleColor(.white, for: .normal)
        useSampleButton.backgroundColor = .systemBlue
        useSampleButton.layer.cornerRadius = 16
        useSampleButton.addTarget(self, action: #selector(useSampleTapped), for: .touchUpInside)

        let buttonStack = UIStackView(arrangedSubviews: [cancelButton, useSampleButton])
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        buttonStack.axis = .vertical
        buttonStack.spacing = 12
        buttonStack.distribution = .fillEqually

        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(previewImageView)
        view.addSubview(summaryLabel)
        view.addSubview(buttonStack)

        // Lay everything out inside a centered, width-capped guide pinned to the safe area so the
        // harness never sits under the status bar or the Duo cover-screen camera cluster and
        // relayouts on a live fold, unfold or rotation (no screen size is cached).
        let safeArea = view.safeAreaLayoutGuide
        let content = UILayoutGuide()
        view.addLayoutGuide(content)

        let preferredContentWidth = content.widthAnchor.constraint(equalToConstant: 560)
        preferredContentWidth.priority = .defaultHigh

        // The preview takes whatever height is left between the labels and the buttons and draws
        // the page aspect-fit inside it, so it never overlaps the buttons on short or wide screens.
        previewImageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        previewImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        previewImageView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        previewImageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: safeArea.topAnchor),
            content.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor),
            content.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            content.leadingAnchor.constraint(greaterThanOrEqualTo: safeArea.leadingAnchor, constant: 24),
            content.trailingAnchor.constraint(lessThanOrEqualTo: safeArea.trailingAnchor, constant: -24),
            preferredContentWidth,

            titleLabel.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: content.trailingAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: content.trailingAnchor),

            previewImageView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 20),
            previewImageView.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            previewImageView.trailingAnchor.constraint(equalTo: content.trailingAnchor),

            summaryLabel.topAnchor.constraint(equalTo: previewImageView.bottomAnchor, constant: 12),
            summaryLabel.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            summaryLabel.trailingAnchor.constraint(equalTo: content.trailingAnchor),

            buttonStack.topAnchor.constraint(equalTo: summaryLabel.bottomAnchor, constant: 16),
            buttonStack.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            buttonStack.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            buttonStack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),

            cancelButton.heightAnchor.constraint(equalToConstant: 52),
            useSampleButton.heightAnchor.constraint(equalToConstant: 52)
        ])

        updatePreviewBorderColor()
        if #available(iOS 17.0, *) {
            registerForTraitChanges([UITraitUserInterfaceStyle.self], action: #selector(updatePreviewBorderColor))
        }
    }

    @objc private func updatePreviewBorderColor() {
        // CGColor does not follow the trait collection, so resolve it for the current appearance.
        previewImageView.layer.borderColor = UIColor.separator.resolvedColor(with: traitCollection).cgColor
    }

    @objc private func cancelTapped() {
        delegate?.simulatorDocumentScannerViewControllerDidCancel(self)
    }

    @objc private func useSampleTapped() {
        delegate?.simulatorDocumentScannerViewController(self, didFinishWith: sampleImages)
    }
}

/**
 Handles presenting the VisionKit document scanner and returning results.
 */
class DocScanner: NSObject {
    private weak var viewController: UIViewController?
    private var successHandler: ([String]) -> Void
    private var errorHandler: (String) -> Void
    private var cancelHandler: () -> Void
    private var responseType: String
    private var croppedImageQuality: Int
    private var brightness: Float
    private var contrast: Float
    private var maxNumDocuments: Int?
    private var letUserAdjustCrop: Bool
    private var reviewCapturedDocument: Bool
    private let ciContext = CIContext()

    init(
        _ viewController: UIViewController? = nil,
        successHandler: @escaping ([String]) -> Void = { _ in },
        errorHandler: @escaping (String) -> Void = { _ in },
        cancelHandler: @escaping () -> Void = {},
        responseType: String = ResponseType.imageFilePath,
        croppedImageQuality: Int = 100,
        brightness: Float = 0.0,
        contrast: Float = 1.0,
        maxNumDocuments: Int? = nil,
        letUserAdjustCrop: Bool = true,
        reviewCapturedDocument: Bool = false
    ) {
        self.viewController = viewController
        self.successHandler = successHandler
        self.errorHandler = errorHandler
        self.cancelHandler = cancelHandler
        self.responseType = responseType
        self.croppedImageQuality = croppedImageQuality
        self.brightness = brightness
        self.contrast = contrast
        self.maxNumDocuments = maxNumDocuments
        self.letUserAdjustCrop = letUserAdjustCrop
        self.reviewCapturedDocument = reviewCapturedDocument
    }

    override convenience init() {
        self.init(nil)
    }

    private var shouldUseSimulatorHarness: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    func startScan() {
        guard let viewController else {
            errorHandler("Bridge view controller unavailable.")
            return
        }

        if shouldUseSimulatorHarness {
            let simulatorController = SimulatorDocumentScannerViewController(
                sampleImages: makeSimulatorSampleImages(),
                delegate: self
            )
            simulatorController.modalPresentationStyle = .fullScreen
            DispatchQueue.main.async {
                viewController.present(simulatorController, animated: true)
            }
            return
        }

        guard VNDocumentCameraViewController.isSupported else {
            errorHandler("VisionKit document scanning is not supported on this device.")
            return
        }

        VisionKitScanSwizzle.prepare(
            limit: maxNumDocuments,
            presentPreviewAfterCapture: reviewCapturedDocument || letUserAdjustCrop
        )

        DispatchQueue.main.async {
            let documentCameraViewController = VNDocumentCameraViewController()
            documentCameraViewController.delegate = self
            VisionKitScanSwizzle.attach(controller: documentCameraViewController)
            viewController.present(documentCameraViewController, animated: true)
        }
    }

    func startScan(
        _ viewController: UIViewController? = nil,
        successHandler: @escaping ([String]) -> Void = { _ in },
        errorHandler: @escaping (String) -> Void = { _ in },
        cancelHandler: @escaping () -> Void = {},
        responseType: String? = ResponseType.imageFilePath,
        croppedImageQuality: Int? = 100,
        brightness: Float? = 0.0,
        contrast: Float? = 1.0,
        maxNumDocuments: Int? = nil,
        letUserAdjustCrop: Bool = true,
        reviewCapturedDocument: Bool = false
    ) {
        self.viewController = viewController
        self.successHandler = successHandler
        self.errorHandler = errorHandler
        self.cancelHandler = cancelHandler
        self.responseType = responseType ?? ResponseType.imageFilePath
        self.croppedImageQuality = croppedImageQuality ?? 100
        self.brightness = brightness ?? 0.0
        self.contrast = contrast ?? 1.0
        self.maxNumDocuments = maxNumDocuments
        self.letUserAdjustCrop = letUserAdjustCrop
        self.reviewCapturedDocument = reviewCapturedDocument

        startScan()
    }

    private func finishScan(with scan: VNDocumentCameraScan) {
        processImages(pageCount: limitedPageCount(total: scan.pageCount)) { index in
            scan.imageOfPage(at: index)
        }
    }

    private func finishScan(with images: [UIImage]) {
        processImages(pageCount: limitedPageCount(total: images.count)) { index in
            images[index]
        }
    }

    private func processImages(pageCount: Int, imageProvider: @escaping (Int) -> UIImage) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let results = try self.makeResults(pageCount: pageCount, imageProvider: imageProvider)
                DispatchQueue.main.async {
                    self.successHandler(results)
                }
            } catch RuntimeError.message(let message) {
                DispatchQueue.main.async {
                    self.errorHandler(message)
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorHandler("Unable to save scanned image: \(error.localizedDescription)")
                }
            }
        }
    }

    private func makeResults(pageCount: Int, imageProvider: @escaping (Int) -> UIImage) throws -> [String] {
        var results: [String] = []
        results.reserveCapacity(pageCount)

        for index in 0 ..< pageCount {
            let result = try autoreleasepool {
                try self.process(image: imageProvider(index), at: index)
            }
            results.append(result)
        }

        return results
    }

    private func process(image: UIImage, at index: Int) throws -> String {
        let adjustedImage = applyBrightnessContrastIfNeeded(to: image)
        guard
            let imageData = adjustedImage.jpegData(
                compressionQuality: CGFloat(croppedImageQuality) / 100.0
            )
        else {
            throw RuntimeError.message("Unable to get scanned document in jpeg format.")
        }

        switch responseType {
        case ResponseType.base64:
            return imageData.base64EncodedString()
        case ResponseType.imageFilePath:
            let imagePath = FileUtil().createImageFile(index)
            try imageData.write(to: imagePath)
            return imagePath.absoluteString
        default:
            throw RuntimeError.message(
                "responseType must be \(ResponseType.base64) or \(ResponseType.imageFilePath)"
            )
        }
    }

    private func limitedPageCount(total: Int) -> Int {
        guard let maxNumDocuments else {
            return total
        }

        return max(0, min(total, maxNumDocuments))
    }

    private func applyBrightnessContrastIfNeeded(to image: UIImage) -> UIImage {
        guard brightness != 0.0 || contrast != 1.0 else {
            return image
        }

        guard let ciImage = CIImage(image: image) else {
            return image
        }

        let filter = CIFilter(name: "CIColorControls")
        filter?.setValue(ciImage, forKey: kCIInputImageKey)
        filter?.setValue(brightness / 255.0, forKey: kCIInputBrightnessKey)
        filter?.setValue(contrast, forKey: kCIInputContrastKey)

        guard let outputImage = filter?.outputImage,
              let cgImage = ciContext.createCGImage(outputImage, from: outputImage.extent)
        else {
            return image
        }

        return UIImage(cgImage: cgImage, scale: image.scale, orientation: .up)
    }

    private func dismiss(_ controller: UIViewController, completion: @escaping () -> Void) {
        DispatchQueue.main.async {
            controller.dismiss(animated: true, completion: completion)
        }
    }

    private func makeSimulatorSampleImages() -> [UIImage] {
        let sampleCount = maxNumDocuments.map { max(1, min($0, 2)) } ?? 2
        return (1 ... sampleCount).map(makeSimulatorSampleImage(pageNumber:))
    }

    private func makeSimulatorSampleImage(pageNumber: Int) -> UIImage {
        let size = CGSize(width: 1240, height: 1754)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let bounds = CGRect(origin: .zero, size: size)
            UIColor(red: 0.92, green: 0.95, blue: 1.0, alpha: 1).setFill()
            context.fill(bounds)

            let paperRect = bounds.insetBy(dx: 90, dy: 110)
            let paperPath = UIBezierPath(roundedRect: paperRect, cornerRadius: 28)
            UIColor.white.setFill()
            paperPath.fill()

            UIColor.black.withAlphaComponent(0.08).setStroke()
            paperPath.lineWidth = 3
            paperPath.stroke()

            let header = "MAESTRO TEST DOCUMENT \(pageNumber)"
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 46, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            header.draw(at: CGPoint(x: paperRect.minX + 70, y: paperRect.minY + 80), withAttributes: headerAttributes)

            let subheader = reviewCapturedDocument
                ? "VisionKit device path, simulator review harness"
                : "VisionKit device path, simulator deterministic harness"
            let subheaderAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .medium),
                .foregroundColor: UIColor.darkGray
            ]
            subheader.draw(
                at: CGPoint(x: paperRect.minX + 70, y: paperRect.minY + 150),
                withAttributes: subheaderAttributes
            )

            UIColor.systemBlue.setStroke()
            for index in 0 ..< 18 {
                let lineY = paperRect.minY + 260 + CGFloat(index * 62)
                let lineRect = CGRect(x: paperRect.minX + 70, y: lineY, width: paperRect.width - 140, height: 6)
                let linePath = UIBezierPath(roundedRect: lineRect, cornerRadius: 3)
                linePath.lineWidth = 1
                linePath.stroke()
            }
        }
    }
}

extension DocScanner: VNDocumentCameraViewControllerDelegate {
    func documentCameraViewController(
        _ controller: VNDocumentCameraViewController,
        didFinishWith scan: VNDocumentCameraScan
    ) {
        VisionKitScanSwizzle.reset()
        dismiss(controller) {
            self.finishScan(with: scan)
        }
    }

    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        VisionKitScanSwizzle.reset()
        dismiss(controller) {
            self.cancelHandler()
        }
    }

    func documentCameraViewController(
        _ controller: VNDocumentCameraViewController,
        didFailWithError error: Error
    ) {
        VisionKitScanSwizzle.reset()
        dismiss(controller) {
            self.errorHandler(error.localizedDescription)
        }
    }
}

extension DocScanner: SimulatorDocumentScannerViewControllerDelegate {
    fileprivate func simulatorDocumentScannerViewControllerDidCancel(_ controller: SimulatorDocumentScannerViewController) {
        dismiss(controller) {
            self.cancelHandler()
        }
    }

    fileprivate func simulatorDocumentScannerViewController(
        _ controller: SimulatorDocumentScannerViewController,
        didFinishWith images: [UIImage]
    ) {
        dismiss(controller) {
            self.finishScan(with: images)
        }
    }
}
