import SwiftUI

struct PopContainer: View {
    @Binding var item: Pop?
    let geometry: IslandGeometry
    /// Where the card is on screen, so touches anywhere else can go to the app.
    var onFrameChange: (CGRect) -> Void = { _ in }
    /// Called once the closing animation is over.
    var onClosed: () -> Void = {}

    /// The pop on screen. It outlives `item` so the closing animation still has something to draw.
    @State private var shown: Pop?
    @State private var isOpen = false
    @State private var drag: CGFloat = 0
    @State private var announced: Pop.ID?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControl

    var body: some View {
        ZStack(alignment: .top) {
            if let shown {
                card(for: shown)
            }
        }
        .task(id: Timing(id: item?.id, duration: item?.duration)) { await itemChanged() }
        .onChange(of: item) { _, new in
            // The same pop with new content, such as more progress. A different pop goes through `itemChanged`.
            guard let new, new.id == shown?.id else { return }
            withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) { shown = new }
        }
        .popHaptic(for: shown)
    }

    /// The closing timer only restarts when one of these changes, so moving the progress doesn't keep a pop open.
    private struct Timing: Equatable {
        let id: Pop.ID?
        let duration: Duration?
    }

    private func card(for pop: Pop) -> some View {
        let isExpanded = isOpen || reduceMotion
        return PopContent(pop: pop, width: geometry.expandedWidth, topPadding: geometry.topPadding) { item = nil }
            .frame(width: geometry.expandedWidth)
            .fixedSize(horizontal: false, vertical: true)
            .opacity(isOpen ? 1 : 0)
            .blur(radius: isExpanded ? 0 : 8)
            .scaleEffect(isExpanded ? 1 : 0.6, anchor: .top)
            .frame(
                width: isExpanded ? geometry.expandedWidth : geometry.collapsedSize.width,
                height: isExpanded ? nil : geometry.collapsedSize.height,
                alignment: .top
            )
            .background(.black)
            .clipShape(shape(isExpanded: isExpanded))
            .contentShape(.rect)
            .opacity(cardOpacity)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { onFrameChange($0) }
            .offset(y: drag + (isExpanded ? geometry.top : geometry.collapsedTop))
            .onTapGesture { item = nil }
            #if !os(tvOS)
            .gesture(swipeUp)
            #endif
    }

    private func shape(isExpanded: Bool) -> some Shape {
        let closed = geometry.collapsedSize.height / 2
        let top = isExpanded ? geometry.topCornerRadius : min(closed, geometry.topCornerRadius)
        let bottom = isExpanded ? geometry.bottomCornerRadius : min(closed, geometry.bottomCornerRadius)
        return .rect(topLeadingRadius: top, bottomLeadingRadius: bottom, bottomTrailingRadius: bottom, topTrailingRadius: top, style: .continuous)
    }

    private var cardOpacity: Double {
        // With Reduce Motion the card fades in place. Otherwise it stays solid and merges with the island.
        reduceMotion && !isOpen ? 0 : 1
    }

    #if !os(tvOS)
    private var swipeUp: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { drag = min(0, $0.translation.height) / 3 }
            .onEnded { value in
                if value.translation.height < -20 { item = nil }
                withAnimation(.snappy) { drag = 0 }
            }
    }
    #endif

    private func itemChanged() async {
        guard let pop = item else {
            await close()
            return
        }
        if shown == nil {
            shown = pop
            // Let the collapsed shape reach the screen first, so there is something to open from.
            try? await Task.sleep(for: .milliseconds(30))
            guard !Task.isCancelled else { return }
        }
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0.28)) {
            shown = item ?? pop
            isOpen = true
        }
        if announced != pop.id {
            announced = pop.id
            AccessibilityNotification.Announcement(pop.announcement).post()
        }

        // Finding a button takes longer with these on, so a pop that has one waits.
        if pop.action != nil, voiceOver || switchControl { return }
        guard let duration = pop.duration else { return }
        try? await Task.sleep(for: duration)
        guard !Task.isCancelled else { return }
        item = nil
    }

    private func close() async {
        if shown != nil {
            withAnimation(reduceMotion ? .easeIn(duration: 0.2) : .spring(duration: 0.4, bounce: 0.1)) {
                isOpen = false
            }
            try? await Task.sleep(for: .milliseconds(420))
            guard !Task.isCancelled else { return }
            shown = nil
        }
        onClosed()
    }
}

extension View {
    @ViewBuilder
    fileprivate func popHaptic(for pop: Pop?) -> some View {
        #if os(visionOS)
        self
        #else
        sensoryFeedback(trigger: pop?.id) { _, _ in
            switch pop?.haptic {
            case .tap: .impact(weight: .light)
            case .success: .success
            case .warning: .warning
            case .error: .error
            case nil: nil
            }
        }
        #endif
    }
}
