import SwiftUI
import Testing
@testable import IslandPop

@Suite struct IslandGeometryTests {
    @Test(arguments: [59, 62, 68] as [CGFloat])
    func opensFromTheIsland(safeAreaTop: CGFloat) {
        let geometry = IslandGeometry(safeAreaTop: safeAreaTop, containerWidth: 402, canHaveIsland: true)
        #expect(geometry.origin == .island)
        #expect(geometry.top == safeAreaTop - 49)
        #expect(geometry.collapsedTop > geometry.top)
    }

    @Test(arguments: [0, 20, 47, 50] as [CGFloat])
    func staysBelowTheSafeAreaWithoutAnIsland(safeAreaTop: CGFloat) {
        let geometry = IslandGeometry(safeAreaTop: safeAreaTop, containerWidth: 390, canHaveIsland: true)
        #expect(geometry.origin == .edge)
        #expect(geometry.top > safeAreaTop)
        #expect(geometry.collapsedTop + geometry.collapsedSize.height < 0)
    }

    @Test func onlyIPhonesHaveAnIsland() {
        // A Mac window with a tall toolbar can have a safe area this large.
        #expect(IslandGeometry(safeAreaTop: 60, containerWidth: 800, canHaveIsland: false).origin == .edge)
    }

    @Test func opensFromTheNotch() {
        let notch = CGSize(width: 185, height: 32)
        let geometry = IslandGeometry(notch: notch, containerWidth: 440)
        #expect(geometry.top == 0)
        #expect(geometry.collapsedSize.width < notch.width)
        #expect(geometry.collapsedSize.height < notch.height)
        #expect(geometry.topPadding > notch.height)
        #expect(geometry.expandedWidth > notch.width)
    }

    @Test func fitsOnAWatch() {
        #expect(IslandGeometry(safeAreaTop: 0, containerWidth: 198).expandedWidth == 190)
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

    @Test func newProgressKeepsTheIdentity() {
        var pop = Pop("Downloading", activity: .progress(0.1), duration: nil)
        let before = pop
        pop.activity = .progress(0.2)
        #expect(pop.id == before.id)
        #expect(pop != before)
    }

    @Test func loadingStaysOpenAndTheOthersClose() {
        #expect(Pop.loading("Loading").duration == nil)
        for pop in [Pop.success("a"), .error("a"), .warning("a"), .info("a")] {
            #expect(pop.duration != nil)
            #expect(pop.haptic != nil)
        }
    }

    @Test func actionsAreEqualOnlyToThemselves() {
        let undo = Pop.Action("Undo") {}
        #expect(undo == undo)
        #expect(undo != Pop.Action("Undo") {})
    }
}
