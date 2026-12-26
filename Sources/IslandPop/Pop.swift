import SwiftUI

/// A short message that opens out of the Dynamic Island.
public struct Pop: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var message: String?
    public var systemImage: String
    public var tint: Color
    /// How long the pop stays open. Pass `nil` to keep it until the person dismisses it.
    public var duration: Duration?

    public init(
        _ title: String,
        message: String? = nil,
        systemImage: String = "bell.fill",
        tint: Color = .accentColor,
        duration: Duration? = .seconds(3)
    ) {
        self.id = UUID()
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.tint = tint
        self.duration = duration
    }

    /// Read by VoiceOver when the pop opens. High priority, so the sound of the button that opened it doesn't cut it off.
    var announcement: AttributedString {
        var text = AttributedString([title, message].compactMap { $0 }.joined(separator: ", "))
        text.accessibilitySpeechAnnouncementPriority = .high
        return text
    }
}
