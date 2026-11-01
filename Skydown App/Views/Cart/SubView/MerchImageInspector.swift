import SwiftUI
import UIKit

/// Inspects an already loaded photograph. Never synthesizes other product views or fetches media.
struct MerchImageInspector: View {
    let image: Image
    let isActive: Bool
    @State private var command = 0
    @State private var zoomOuts = 0
    @State private var resets = 0
    @State private var scale: CGFloat = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            MerchInspectionViewport(image: image, isActive: isActive, command: command, zoomOuts: zoomOuts,
                resets: resets, reduceMotion: reduceMotion, onScaleChange: { scale = $0 })
                .accessibilityLabel(AppLocalized.text("shop.image.inspect", fallback: "Inspect product image"))
                .accessibilityHint(AppLocalized.text("shop.image.zoom_hint", fallback: "Pinch or double-tap to zoom"))
            MerchInspectionControls(scale: scale, onZoomOut: { zoomOuts += 1 },
                onZoomIn: { command += 1 }, onReset: { resets += 1 })
        }
    }
}

private struct MerchInspectionViewport: UIViewControllerRepresentable {
    let image: Image
    let isActive: Bool
    let command: Int
    let zoomOuts: Int
    let resets: Int
    let reduceMotion: Bool
    let onScaleChange: (CGFloat) -> Void

    func makeUIViewController(context: Context) -> MerchInspectionController {
        MerchInspectionController(image: image)
    }

    func updateUIViewController(_ controller: MerchInspectionController, context: Context) {
        controller.onScaleChange = onScaleChange
        controller.apply(active: isActive, command: command, zoomOuts: zoomOuts, resets: resets, animate: !reduceMotion)
    }
}

private final class MerchInspectionController: UIViewController, UIScrollViewDelegate {
    private let scroll = UIScrollView()
    private let host: UIHostingController<AnyView>
    private var viewport = CGSize.zero
    private var lastCommand = 0
    private var lastReset = 0
    private var lastZoomOut = 0
    var onScaleChange: ((CGFloat) -> Void)?

    init(image: Image) {
        host = UIHostingController(rootView: AnyView(image.resizable().scaledToFit()))
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { return nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        scroll.minimumZoomScale = 1
        scroll.maximumZoomScale = 4
        scroll.bouncesZoom = false
        scroll.delegate = self
        scroll.showsVerticalScrollIndicator = false
        scroll.showsHorizontalScrollIndicator = false
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.panGestureRecognizer.isEnabled = false
        scroll.backgroundColor = .clear
        view.addSubview(scroll)
        addChild(host)
        host.view.backgroundColor = .clear
        scroll.addSubview(host.view)
        host.didMove(toParent: self)
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(toggleZoom(_:)))
        doubleTap.numberOfTapsRequired = 2
        scroll.addGestureRecognizer(doubleTap)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        scroll.frame = view.bounds
        guard viewport != view.bounds.size else { return }
        viewport = view.bounds.size
        scroll.setZoomScale(1, animated: false)
        host.view.frame = CGRect(origin: .zero, size: viewport)
        scroll.contentSize = viewport
        scroll.contentOffset = .zero
    }

    func apply(active: Bool, command: Int, zoomOuts: Int, resets: Int, animate: Bool) {
        loadViewIfNeeded()
        if !active || resets != lastReset {
            scroll.setZoomScale(1, animated: active && animate)
        } else if command != lastCommand {
            scroll.setZoomScale(min(4, scroll.zoomScale * 1.5), animated: animate)
        } else if zoomOuts != lastZoomOut {
            scroll.setZoomScale(max(1, scroll.zoomScale / 1.5), animated: animate)
        }
        lastCommand = command
        lastReset = resets
        lastZoomOut = zoomOuts
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { host.view }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        // Leave the surrounding gallery's horizontal swipe alone at original size.
        scrollView.panGestureRecognizer.isEnabled = scrollView.zoomScale > 1.01
        let currentScale = scrollView.zoomScale
        // UIKit may call this during a SwiftUI update; publish only after that update,
        // and reject a value superseded by a reset or another gesture.
        DispatchQueue.main.async { [weak self] in
            guard let self, abs(self.scroll.zoomScale - currentScale) < 0.005 else { return }
            self.onScaleChange?(currentScale)
        }
    }

    @objc private func toggleZoom(_ recognizer: UITapGestureRecognizer) {
        let scale: CGFloat = scroll.zoomScale > 1.01 ? 1 : 2.5
        let point = recognizer.location(in: host.view)
        let rect = CGRect(x: point.x - scroll.bounds.width / scale / 2,
                          y: point.y - scroll.bounds.height / scale / 2,
                          width: scroll.bounds.width / scale, height: scroll.bounds.height / scale)
        // Direct gesture feedback is native; programmatic controls respect Reduce Motion.
        scroll.zoom(to: rect, animated: !UIAccessibility.isReduceMotionEnabled)
    }
}
