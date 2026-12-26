import SwiftUI

struct PopContent: View {
    let pop: Pop
    let width: CGFloat
    /// Keeps the content clear of the island's cameras, which sit on top of the card.
    let topPadding: CGFloat
    let dismiss: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Whether the button goes under the text, because there isn't room next to it.
    private var isStacked: Bool { dynamicTypeSize.isAccessibilitySize || width < 260 }

    var body: some View {
        let layout = isStacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            message
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(Text("Dismisses the message"))
                .accessibilityAction { dismiss() }
                .accessibilityAction(.escape) { dismiss() }
            if let action = pop.action {
                button(for: action)
            }
        }
        .padding(.horizontal, width < 260 ? 14 : 20)
        .padding(.top, topPadding)
        .padding(.bottom, 18)
        // The card is black in light mode too.
        .environment(\.colorScheme, .dark)
    }

    private var message: some View {
        HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center, spacing: width < 260 ? 10 : 14) {
            icon
            VStack(alignment: .leading, spacing: 2) {
                Text(pop.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                if let message = pop.message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }
                if case .progress(let value) = pop.activity {
                    ProgressBar(value: min(max(value, 0), 1), tint: pop.tint)
                        .padding(.top, 8)
                }
            }
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 4)
            Spacer(minLength: 0)
        }
    }

    private var icon: some View {
        let size: CGFloat = width < 260 ? 32 : 44
        return Group {
            if pop.activity == .spinner {
                ProgressView()
                    .progressViewStyle(.circular)
                    .controlSize(.small)
                    .tint(.white)
            } else {
                Image(systemName: pop.systemImage)
                    .font(.system(size: size * 0.45, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .background(pop.tint, in: .rect(cornerRadius: size * 0.27, style: .continuous))
        .accessibilityHidden(true)
    }

    private func button(for action: Pop.Action) -> some View {
        Button {
            // Close first, so the handler can open another pop.
            dismiss()
            action.handler()
        } label: {
            Text(action.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .frame(maxWidth: isStacked ? .infinity : nil, minHeight: 44)
                .background(.white.opacity(0.18), in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: !isStacked, vertical: true)
    }
}

/// Drawn here because macOS turns the system's bar gray in a window that isn't active, and a pop's window never is.
private struct ProgressBar: View {
    let value: Double
    let tint: Color

    var body: some View {
        Capsule()
            .fill(.white.opacity(0.18))
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(tint)
                        .frame(width: proxy.size.width * value)
                }
            }
            .clipShape(.capsule)
            .frame(height: 5)
            .accessibilityRepresentation { ProgressView(value: value) }
    }
}
