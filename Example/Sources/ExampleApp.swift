import IslandPop
import SwiftUI

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var pop: Pop?

    var body: some View {
        NavigationStack {
            List {
                Button("Ferry is leaving") {
                    pop = Pop("Kadıköy ferry", message: "Leaves in 4 minutes", systemImage: "ferry.fill", tint: .teal)
                }
                Button("Changes saved") {
                    pop = Pop("Changes saved", systemImage: "checkmark", tint: .green)
                }
                Button("Stays until dismissed") {
                    pop = Pop("No connection", message: "Tap or swipe up to close", systemImage: "wifi.slash", tint: .orange, duration: nil)
                }
                Button("Long message") {
                    pop = Pop(
                        "Your ticket was moved",
                        message: "The 18:40 ferry is full, so you now have a seat on the 19:05 from the same pier.",
                        systemImage: "ticket.fill",
                        tint: .indigo,
                        duration: nil
                    )
                }
            }
            .navigationTitle("IslandPop")
        }
        .islandPop($pop)
    }
}
