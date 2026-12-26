# IslandPop

[![Tests](https://github.com/HaydarTaha/IslandPop/actions/workflows/tests.yml/badge.svg)](https://github.com/HaydarTaha/IslandPop/actions/workflows/tests.yml)
[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FHaydarTaha%2FIslandPop%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/HaydarTaha/IslandPop)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FHaydarTaha%2FIslandPop%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/HaydarTaha/IslandPop)

Short in-app messages that open out of the Dynamic Island, for SwiftUI. On a MacBook they open out of the camera notch.

<img src="Docs/demo.gif" width="402" alt="A message about the Kadıköy ferry opens out of the Dynamic Island and closes back into it.">

<img src="Docs/demo-mac.gif" width="760" alt="On a MacBook, messages open out of the camera notch: a ferry about to leave, a deleted ticket with an Undo button, and a download with a progress bar.">

## Use it

Attach `islandPop` once, near the root of your app, and set the value to show a message.

```swift
import IslandPop
import SwiftUI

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

A pop closes by itself after a few seconds. Pass another `duration`, or `nil` to keep it open until someone taps it or swipes it up. Setting a new value while one is open replaces it.

### Ready-made or your own

`.success`, `.error`, `.warning`, `.info` and `.loading` come with an icon, a color and, except for loading, a haptic. Or choose everything yourself:

```swift
pop = Pop("Kadıköy ferry", message: "Leaves in 4 minutes", systemImage: "ferry.fill", tint: .teal, haptic: .tap)
```

### Add a button

```swift
pop = Pop("Ticket deleted", systemImage: "trash.fill", tint: .red, action: .init("Undo") {
    restoreTicket()
}, duration: .seconds(6))
```

### Show progress

Change the pop that is open, and its bar moves:

```swift
pop = Pop("Downloading map", systemImage: "arrow.down", activity: .progress(0), duration: nil)
pop?.activity = .progress(0.5)
pop = .success("Map downloaded")
```

## Install

In Xcode, choose File > Add Package Dependencies and enter:

```
https://github.com/HaydarTaha/IslandPop
```

Requires iOS 17, macOS 14, tvOS 17, watchOS 10 or visionOS 1. It is tested on iPhone and Mac. The other platforms build, but nobody has tried them on a device yet.

## Good to know

- On iPhones without a Dynamic Island, iPads, and Mac screens without a notch, the message slides down from the top of the screen.
- It appears above sheets, full screen covers and alerts, and the rest of the screen keeps working.
- On the Mac it appears on the screen your window is on, and stays visible if the person switches to another app before it closes.
- On tvOS, watchOS and visionOS it appears at the top of the view you attach it to, so a sheet covers it.
- With Reduce Motion on, it fades in place. Each message is announced to VoiceOver, and a message with a button stays open until it's dismissed while VoiceOver is on. Nobody has tried it with VoiceOver on a real device yet, so please open an issue if something sounds wrong.
- Messages follow the person's text size, up to the largest accessibility sizes. At regular sizes, titles and messages show up to four lines each.
- It isn't a Live Activity: on iPhone and iPad, nothing shows once the person leaves your app.

## Example

Open `Example/IslandPopExample.xcodeproj` and run it on a simulator or your Mac.

## License

MIT
