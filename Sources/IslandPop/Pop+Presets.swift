import SwiftUI

extension Pop {
    /// A green checkmark.
    public static func success(_ title: String, message: String? = nil, action: Action? = nil, duration: Duration? = .seconds(3)) -> Pop {
        Pop(title, message: message, systemImage: "checkmark", tint: .green, action: action, haptic: .success, duration: duration)
    }

    /// A red cross.
    public static func error(_ title: String, message: String? = nil, action: Action? = nil, duration: Duration? = .seconds(4)) -> Pop {
        Pop(title, message: message, systemImage: "xmark", tint: .red, action: action, haptic: .error, duration: duration)
    }

    /// An orange exclamation mark.
    public static func warning(_ title: String, message: String? = nil, action: Action? = nil, duration: Duration? = .seconds(4)) -> Pop {
        Pop(title, message: message, systemImage: "exclamationmark", tint: .orange, action: action, haptic: .warning, duration: duration)
    }

    /// A blue information sign.
    public static func info(_ title: String, message: String? = nil, action: Action? = nil, duration: Duration? = .seconds(3)) -> Pop {
        Pop(title, message: message, systemImage: "info", tint: .blue, action: action, haptic: .tap, duration: duration)
    }

    /// A spinner. It stays open until you set another pop or `nil`.
    public static func loading(_ title: String, message: String? = nil, action: Action? = nil) -> Pop {
        Pop(title, message: message, tint: .gray, activity: .spinner, action: action, duration: nil)
    }
}
