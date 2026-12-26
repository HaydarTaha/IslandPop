import SwiftUI

extension View {
    /// Shows a pop that opens out of the Dynamic Island whenever `item` is set.
    ///
    /// Attach it once, near the root of the app. On iPhone, iPad and Mac the pop appears above everything, including sheets.
    /// On a MacBook it opens out of the camera notch. On other platforms it appears at the top of this view.
    ///
    /// `item` goes back to `nil` when the pop closes. Setting a new value while one is open replaces it.
    public func islandPop(_ item: Binding<Pop?>) -> some View {
        #if os(iOS) || os(macOS)
        background { PopWindowHost(item: item).accessibilityHidden(true) }
        #else
        overlay { PopLayer(item: item) }
        #endif
    }
}

/// Fills the space it gets and puts the pop at the top of it.
struct PopLayer: View {
    @Binding var item: Pop?
    var onFrameChange: (CGRect) -> Void = { _ in }
    var onClosed: () -> Void = {}

    var body: some View {
        GeometryReader { proxy in
            PopContainer(
                item: $item,
                geometry: IslandGeometry(
                    safeAreaTop: proxy.safeAreaInsets.top,
                    containerWidth: proxy.size.width
                ),
                onFrameChange: onFrameChange,
                onClosed: onClosed
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
        }
    }
}
