import SwiftUI

extension View {
    /// Shows a pop that opens out of the Dynamic Island whenever `item` is set.
    ///
    /// Attach it once, near the root of the app, so the pop covers the full screen.
    /// `item` goes back to `nil` when the pop closes. Setting a new value while one is open replaces it.
    public func islandPop(_ item: Binding<Pop?>) -> some View {
        modifier(IslandPopModifier(item: item))
    }
}

struct IslandPopModifier: ViewModifier {
    @Binding var item: Pop?

    func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { proxy in
                PopContainer(
                    item: $item,
                    geometry: IslandGeometry(
                        safeAreaTop: proxy.safeAreaInsets.top,
                        containerWidth: proxy.size.width
                    )
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea()
            }
        }
    }
}
