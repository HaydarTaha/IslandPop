#if os(macOS)
import AppKit
import SwiftUI

/// Shows the pop at the top of the screen the app's window is on, out of the camera notch if there is one.
///
/// The panel only exists while a pop is open.
struct PopWindowHost: NSViewRepresentable {
    @Binding var item: Pop?

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> AnchorView {
        let view = AnchorView()
        view.onMoveToWindow = { [weak coordinator = context.coordinator] in coordinator?.update() }
        context.coordinator.anchor = view
        return view
    }

    func updateNSView(_ view: AnchorView, context: Context) {
        context.coordinator.item = $item
        context.coordinator.environment = context.environment
        context.coordinator.update()
    }

    static func dismantleNSView(_ view: AnchorView, coordinator: Coordinator) {
        coordinator.close()
    }

    /// Tells us which window, and so which screen, the app's view is in.
    final class AnchorView: NSView {
        var onMoveToWindow: () -> Void = {}

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            onMoveToWindow()
        }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }

    @MainActor
    final class Coordinator {
        weak var anchor: NSView?
        var item: Binding<Pop?>?
        var environment = EnvironmentValues()
        private var panel: PopPanel?

        func update() {
            guard let item else { return }
            if let panel {
                panel.host.rootView = content(item: item, panel: panel)
            } else if item.wrappedValue != nil, let screen = anchor?.window?.screen {
                let panel = PopPanel(screen: screen)
                panel.host.rootView = content(item: item, panel: panel)
                panel.orderFrontRegardless()
                self.panel = panel
            }
        }

        func close() {
            panel?.orderOut(nil)
            panel = nil
        }

        private func content(item: Binding<Pop?>, panel: PopPanel) -> AnyView {
            // A window doesn't inherit the app's environment, so pass on what changes how a pop looks.
            AnyView(
                PopContainer(
                    item: item,
                    geometry: panel.geometry,
                    onFrameChange: { [weak panel] in panel?.makeRoom(for: $0) },
                    onClosed: { [weak self] in
                        if self?.item?.wrappedValue == nil { self?.close() }
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .environment(\.locale, environment.locale)
                .environment(\.layoutDirection, environment.layoutDirection)
                .environment(\.dynamicTypeSize, environment.dynamicTypeSize)
            )
        }
    }
}

/// Clicks work without bringing the app to the front.
final class PopPanel: NSPanel {
    let host = PopHostingView(rootView: AnyView(EmptyView()))
    let geometry: IslandGeometry

    init(screen: NSScreen) {
        let size = CGSize(width: min(IslandGeometry.maxWidth + 40, screen.frame.width), height: 140)
        if let notch = screen.notchSize {
            geometry = IslandGeometry(notch: notch, containerWidth: size.width)
        } else {
            let menuBar = screen.frame.maxY - screen.visibleFrame.maxY
            geometry = IslandGeometry(safeAreaTop: menuBar, containerWidth: size.width)
        }
        super.init(
            contentRect: CGRect(x: screen.frame.midX - size.width / 2, y: screen.frame.maxY - size.height, width: size.width, height: size.height),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        // Above the menu bar, which is where the notch is.
        level = .statusBar
        collectionBehavior = [.fullScreenAuxiliary, .ignoresCycle]
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        host.safeAreaRegions = []
        host.sizingOptions = []
        contentView = host
    }

    /// The app's own window keeps the keyboard.
    override var canBecomeKey: Bool { false }

    /// AppKit would otherwise push the panel down, below the menu bar.
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }

    /// Grows with a tall card. The panel stays small otherwise, to keep clear of what's below it.
    func makeRoom(for card: CGRect) {
        let needed = card.maxY + 24
        guard needed > frame.height else { return }
        setFrame(CGRect(x: frame.minX, y: frame.maxY - needed, width: frame.width, height: needed), display: true)
    }
}

final class PopHostingView: NSHostingView<AnyView> {
    /// Lets the first click press a button, even when another app is in front.
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

extension NSScreen {
    /// The size of the camera notch, or `nil` on a screen without one.
    fileprivate var notchSize: CGSize? {
        guard safeAreaInsets.top > 0, let left = auxiliaryTopLeftArea, let right = auxiliaryTopRightArea else { return nil }
        let width = frame.width - left.width - right.width
        return width > 0 ? CGSize(width: width, height: safeAreaInsets.top) : nil
    }
}
#endif
