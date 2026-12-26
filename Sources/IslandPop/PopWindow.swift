#if os(iOS)
import SwiftUI
import UIKit

/// Shows the pop in a window of its own, so sheets, full screen covers and alerts don't hide it.
///
/// The window only exists while a pop is open.
struct PopWindowHost: UIViewRepresentable {
    @Binding var item: Pop?

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> AnchorView {
        let view = AnchorView()
        view.isUserInteractionEnabled = false
        view.onMoveToWindow = { [weak coordinator = context.coordinator] in coordinator?.update() }
        context.coordinator.anchor = view
        return view
    }

    func updateUIView(_ view: AnchorView, context: Context) {
        context.coordinator.item = $item
        context.coordinator.environment = context.environment
        context.coordinator.update()
    }

    static func dismantleUIView(_ view: AnchorView, coordinator: Coordinator) {
        coordinator.close()
    }

    /// Tells us which scene the app's view is in.
    final class AnchorView: UIView {
        var onMoveToWindow: () -> Void = {}

        override func didMoveToWindow() {
            super.didMoveToWindow()
            onMoveToWindow()
        }
    }

    @MainActor
    final class Coordinator {
        weak var anchor: UIView?
        var item: Binding<Pop?>?
        var environment = EnvironmentValues()
        private var window: PopWindow?

        func update() {
            guard let item else { return }
            if let window {
                window.host.rootView = content(item: item, window: window)
            } else if item.wrappedValue != nil, let source = anchor?.window, let scene = source.windowScene {
                let window = PopWindow(scene: scene, below: source)
                window.host.rootView = content(item: item, window: window)
                window.isHidden = false
                self.window = window
            }
        }

        func close() {
            window?.isHidden = true
            window = nil
        }

        private func content(item: Binding<Pop?>, window: PopWindow) -> AnyView {
            // A window doesn't inherit the app's environment, so pass on what changes how a pop looks.
            AnyView(
                PopLayer(
                    item: item,
                    onFrameChange: { [weak window] in window?.cardFrame = $0 },
                    onClosed: { [weak self] in
                        if self?.item?.wrappedValue == nil { self?.close() }
                    }
                )
                .environment(\.locale, environment.locale)
                .environment(\.layoutDirection, environment.layoutDirection)
                .environment(\.dynamicTypeSize, environment.dynamicTypeSize)
            )
        }
    }
}

final class PopWindow: UIWindow {
    let host: PopHostingController
    /// Only touches inside this area are for the pop.
    var cardFrame: CGRect = .zero

    init(scene: UIWindowScene, below source: UIWindow) {
        host = PopHostingController(rootView: AnyView(EmptyView()))
        host.source = source
        host.statusBarStyle = scene.statusBarManager?.statusBarStyle ?? .default
        host.isStatusBarHidden = scene.statusBarManager?.isStatusBarHidden ?? false
        super.init(windowScene: scene)
        windowLevel = .alert + 1
        backgroundColor = .clear
        host.view.backgroundColor = .clear
        rootViewController = host
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// The app's own window keeps the keyboard and its focus.
    override var canBecomeKey: Bool { false }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        cardFrame.contains(point) ? super.hitTest(point, with: event) : nil
    }
}

/// The topmost window decides on the status bar and rotation, so this one answers the way the app does.
final class PopHostingController: UIHostingController<AnyView> {
    weak var source: UIWindow?
    var statusBarStyle: UIStatusBarStyle = .default
    var isStatusBarHidden = false

    override var preferredStatusBarStyle: UIStatusBarStyle { statusBarStyle }
    override var prefersStatusBarHidden: Bool { isStatusBarHidden }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        source?.rootViewController?.supportedInterfaceOrientations ?? super.supportedInterfaceOrientations
    }
}
#endif
