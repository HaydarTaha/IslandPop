# ``IslandPop``

Short in-app messages that open out of the Dynamic Island, or the notch of a MacBook.

## Overview

Attach `islandPop(_:)` once, near the root of your app, and set the value to show a message.

```swift
struct ContentView: View {
    @State private var pop: Pop?

    var body: some View {
        Button("Save") {
            pop = .success("Changes saved")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .islandPop($pop)
    }
}
```

The value goes back to `nil` when the message closes. Set a new one to replace the message that is open, or change its ``Pop/activity`` to move a progress bar.

## Topics

### Messages

- ``Pop``
- ``Pop/Action``
- ``Pop/Activity``
- ``Pop/Haptic``
