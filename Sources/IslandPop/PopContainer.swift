import SwiftUI

struct PopContainer: View {
    @Binding var item: Pop?
    let geometry: IslandGeometry

    /// The pop on screen. It outlives `item` so the closing animation still has something to draw.
    @State private var shown: Pop?
    @State private var isOpen = false
    @State private var drag: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .top) {
            if let shown {
                card(for: shown)
            }
        }
        .task(id: item?.id) { await itemChanged() }
    }

    private func card(for pop: Pop) -> some View {
        let isExpanded = isOpen || reduceMotion
        return PopContent(pop: pop, topPadding: geometry.hasIsland ? 44 : 18)
            .frame(width: geometry.expandedWidth)
            .fixedSize(horizontal: false, vertical: true)
            .opacity(isOpen ? 1 : 0)
            .blur(radius: isExpanded ? 0 : 8)
            .scaleEffect(isExpanded ? 1 : 0.6, anchor: .top)
            .frame(
                width: isExpanded ? geometry.expandedWidth : IslandGeometry.collapsedSize.width,
                height: isExpanded ? nil : IslandGeometry.collapsedSize.height,
                alignment: .top
            )
            .background(.black)
            .clipShape(.rect(cornerRadius: isExpanded ? 36 : IslandGeometry.collapsedSize.height / 2, style: .continuous))
            .contentShape(.rect)
            .opacity(cardOpacity)
            .offset(y: drag + (isExpanded ? geometry.top : geometry.collapsedTop))
            .onTapGesture { item = nil }
            .gesture(swipeUp)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(Text("Dismisses the message"))
            .accessibilityAction(.escape) { item = nil }
    }

    private var cardOpacity: Double {
        // With Reduce Motion the card fades in place. Otherwise it stays solid and merges with the island.
        reduceMotion && !isOpen ? 0 : 1
    }

    private var swipeUp: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { drag = min(0, $0.translation.height) / 3 }
            .onEnded { value in
                if value.translation.height < -20 { item = nil }
                withAnimation(.snappy) { drag = 0 }
            }
    }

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
            shown = pop
            isOpen = true
        }
        AccessibilityNotification.Announcement(pop.announcement).post()

        guard let duration = pop.duration else { return }
        try? await Task.sleep(for: duration)
        guard !Task.isCancelled else { return }
        item = nil
    }

    private func close() async {
        guard shown != nil else { return }
        withAnimation(reduceMotion ? .easeIn(duration: 0.2) : .spring(duration: 0.4, bounce: 0.1)) {
            isOpen = false
        }
        try? await Task.sleep(for: .milliseconds(420))
        guard !Task.isCancelled else { return }
        shown = nil
    }
}

struct PopContent: View {
    let pop: Pop
    /// Keeps the content clear of the island's cameras, which sit on top of the card.
    let topPadding: CGFloat
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center, spacing: 14) {
            Image(systemName: pop.systemImage)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(pop.tint, in: .rect(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(pop.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                if let message = pop.message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 4)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, topPadding)
        .padding(.bottom, 18)
    }
}
