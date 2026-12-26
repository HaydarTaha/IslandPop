import CoreGraphics

/// Where a pop starts and how far it opens, worked out from the screen it's on.
struct IslandGeometry: Equatable {
    /// Smaller than every Dynamic Island so far, so a closed pop hides completely behind it.
    static let islandSize = CGSize(width: 90, height: 32)
    static let maxWidth: CGFloat = 400
    private static let cornerRadius: CGFloat = 36

    enum Origin: Equatable {
        case island
        /// The camera notch of a MacBook, which touches the top edge of the screen.
        case notch
        /// Nothing to open from, so the pop slides down from above the screen.
        case edge
    }

    let origin: Origin
    let collapsedSize: CGSize
    /// Distance from the top of the screen when open.
    let top: CGFloat
    let collapsedTop: CGFloat
    let expandedWidth: CGFloat
    /// Keeps the text clear of the cameras, which sit on top of the card.
    let topPadding: CGFloat
    /// A card that touches the top edge of the screen has square corners there.
    let topCornerRadius: CGFloat
    let bottomCornerRadius = Self.cornerRadius

    /// - Parameter canHaveIsland: Only iPhones have one. Other devices can report a safe area just as large.
    init(safeAreaTop: CGFloat, containerWidth: CGFloat, canHaveIsland: Bool = Self.isIslandPossible) {
        // Notched iPhones report at most 50 points, and iPhones with a Dynamic Island report 59 or more.
        let hasIsland = canHaveIsland && safeAreaTop > 55
        origin = hasIsland ? .island : .edge
        collapsedSize = Self.islandSize
        // On an island the card starts a point above it, to cover its edge.
        top = hasIsland ? safeAreaTop - 49 : safeAreaTop + 8
        // Without an island there is nothing to hide behind, so a closed pop waits above the screen.
        collapsedTop = hasIsland ? top + 3 : -120
        expandedWidth = Self.width(in: containerWidth)
        topPadding = hasIsland ? 44 : 18
        topCornerRadius = Self.cornerRadius
    }

    /// For a screen whose notch has this size.
    init(notch: CGSize, containerWidth: CGFloat) {
        origin = .notch
        // A little smaller than the notch, so its edge never shows around a closed pop.
        collapsedSize = CGSize(width: max(0, notch.width - 8), height: max(0, notch.height - 4))
        top = 0
        collapsedTop = 0
        expandedWidth = Self.width(in: containerWidth)
        topPadding = notch.height + 8
        topCornerRadius = 0
    }

    private static func width(in container: CGFloat) -> CGFloat {
        max(0, min(container - (container < 260 ? 8 : 24), maxWidth))
    }

    static var isIslandPossible: Bool {
        #if os(iOS)
        true
        #else
        false
        #endif
    }
}
