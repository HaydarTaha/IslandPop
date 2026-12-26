import CoreGraphics

/// Where a pop starts and how far it opens, worked out from the screen's safe area.
struct IslandGeometry: Equatable {
    /// Smaller than every Dynamic Island so far, so a closed pop hides completely behind it.
    static let collapsedSize = CGSize(width: 90, height: 32)
    static let maxWidth: CGFloat = 400

    let hasIsland: Bool
    /// Distance from the top of the screen when open. On an island it starts a point above it, to cover its edge.
    let top: CGFloat
    let collapsedTop: CGFloat
    let expandedWidth: CGFloat

    init(safeAreaTop: CGFloat, containerWidth: CGFloat) {
        // Notched iPhones report at most 50 points, and iPhones with a Dynamic Island report 59 or more.
        hasIsland = safeAreaTop > 55
        top = hasIsland ? safeAreaTop - 49 : safeAreaTop + 8
        // Without an island there is nothing to hide behind, so a closed pop waits above the screen.
        collapsedTop = hasIsland ? top + 3 : -120
        expandedWidth = max(0, min(containerWidth - 24, Self.maxWidth))
    }
}
