import SwiftUI
import Testing
@testable import IslandPop

@Suite struct IslandGeometryTests {
    @Test(arguments: [59, 62, 68] as [CGFloat])
    func opensFromTheIsland(safeAreaTop: CGFloat) {
        let geometry = IslandGeometry(safeAreaTop: safeAreaTop, containerWidth: 402)
        #expect(geometry.hasIsland)
        #expect(geometry.top == safeAreaTop - 49)
        #expect(geometry.collapsedTop > geometry.top)
    }

    @Test(arguments: [0, 20, 47, 50] as [CGFloat])
    func staysBelowTheSafeAreaWithoutAnIsland(safeAreaTop: CGFloat) {
        let geometry = IslandGeometry(safeAreaTop: safeAreaTop, containerWidth: 390)
        #expect(!geometry.hasIsland)
        #expect(geometry.top > safeAreaTop)
        #expect(geometry.collapsedTop + IslandGeometry.collapsedSize.height < 0)
    }

    @Test func widthFollowsTheScreenUpToALimit() {
        #expect(IslandGeometry(safeAreaTop: 59, containerWidth: 393).expandedWidth == 369)
        #expect(IslandGeometry(safeAreaTop: 24, containerWidth: 1024).expandedWidth == IslandGeometry.maxWidth)
        #expect(IslandGeometry(safeAreaTop: 0, containerWidth: 0).expandedWidth == 0)
    }
}

@Suite struct PopTests {
    @Test func announcementJoinsTitleAndMessage() {
        #expect(String(Pop("Saved").announcement.characters) == "Saved")
        #expect(String(Pop("Saved", message: "All changes are safe").announcement.characters) == "Saved, All changes are safe")
    }

    @Test func announcementIsHighPriority() {
        #expect(Pop("Saved").announcement.accessibilitySpeechAnnouncementPriority == .high)
    }

    @Test func samePopShownTwiceHasTwoIdentities() {
        #expect(Pop("Saved") != Pop("Saved"))
    }
}
