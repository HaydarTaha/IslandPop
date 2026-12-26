import SwiftUI

/// A short message that opens out of the Dynamic Island.
public struct Pop: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var title: String
    public var message: String?
    public var systemImage: String
    public var tint: Color
    /// Shows that work is going on. Change it on the pop that is open to move its progress bar.
    public var activity: Activity?
    /// A button inside the pop, such as Undo.
    public var action: Action?
    /// Played when the pop opens, on devices that can.
    public var haptic: Haptic?
    /// How long the pop stays open. Pass `nil` to keep it until the person dismisses it.
    public var duration: Duration?

    public init(
        _ title: String,
        message: String? = nil,
        systemImage: String = "bell.fill",
        tint: Color = .accentColor,
        activity: Activity? = nil,
        action: Action? = nil,
        haptic: Haptic? = nil,
        duration: Duration? = .seconds(3)
    ) {
        self.id = UUID()
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.tint = tint
        self.activity = activity
        self.action = action
        self.haptic = haptic
        self.duration = duration
    }

    /// Read by VoiceOver when the pop opens. High priority, so the sound of the button that opened it doesn't cut it off.
    var announcement: AttributedString {
        var text = AttributedString([title, message].compactMap { $0 }.joined(separator: ", "))
        text.accessibilitySpeechAnnouncementPriority = .high
        return text
    }
}

extension Pop {
    public enum Activity: Equatable, Sendable {
        /// A spinner in place of the image, for work of unknown length.
        case spinner
        /// A bar under the text, from 0 to 1.
        case progress(Double)
    }

    /// A button inside a pop. The pop closes after it runs.
    public struct Action: Equatable, Sendable {
        let id = UUID()
        public let title: String
        let handler: @MainActor @Sendable () -> Void

        public init(_ title: String, handler: @escaping @MainActor @Sendable () -> Void) {
            self.title = title
            self.handler = handler
        }

        public static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    }

    public enum Haptic: Equatable, Sendable {
        case tap, success, warning, error
    }
}
