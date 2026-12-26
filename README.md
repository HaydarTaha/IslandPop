# IslandPop

[![Tests](https://github.com/HaydarTaha/IslandPop/actions/workflows/tests.yml/badge.svg)](https://github.com/HaydarTaha/IslandPop/actions/workflows/tests.yml)

Short in-app messages that open out of the Dynamic Island, for SwiftUI.

<img src="Docs/demo.gif" width="402" alt="A message about the Kadıköy ferry opens out of the Dynamic Island and closes back into it.">

## Use it

Attach `islandPop` once, near the root of your app, and set the value to show a message.

```swift
import IslandPop
import SwiftUI

struct ContentView: View {
    @State private var pop: Pop?

    var body: some View {
        Button("Save") {
            pop = Pop("Changes saved", systemImage: "checkmark", tint: .green)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .islandPop($pop)
    }
}
```

A pop closes after 3 seconds. Pass another `duration`, or `nil` to keep it open until someone taps it or swipes it up. Setting a new value while one is open replaces it.

## Install

In Xcode, choose File > Add Package Dependencies and enter:

```
https://github.com/HaydarTaha/IslandPop
```

Requires iOS 17 or later.

## Good to know

- On iPhones without a Dynamic Island, the message slides down from the top of the screen.
- With Reduce Motion on, it fades in place. VoiceOver reads each message aloud.
- Messages follow the person's text size, up to the largest accessibility sizes. At regular sizes, titles and messages show up to four lines each.
- It draws inside your app's own view, so a sheet or full screen cover appears above it. Add `islandPop` inside the sheet if you need messages there.
- It isn't a Live Activity: nothing shows once the person leaves your app.

## Example

Open `Example/IslandPopExample.xcodeproj` and run it on a simulator.

## License

MIT
