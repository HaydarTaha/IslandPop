import IslandPop
import SwiftUI

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                #if os(macOS)
                .frame(minWidth: 420, minHeight: 560)
                #endif
        }
    }
}

struct ContentView: View {
    @State private var pop: Pop?
    @State private var isSheetOpen = false
    @State private var isDeleted = false

    var body: some View {
        NavigationStack {
            List {
                Section("Messages") {
                    Button("Ferry is leaving") {
                        pop = Pop("Kadıköy ferry", message: "Leaves in 4 minutes", systemImage: "ferry.fill", tint: .teal, haptic: .tap)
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
                Section("Ready-made") {
                    Button("Success") { pop = .success("Changes saved") }
                    Button("Error") { pop = .error("Payment failed", message: "Your card wasn't charged") }
                    Button("Warning") { pop = .warning("Storage almost full") }
                    Button("Info") { pop = .info("New timetable", message: "Starts on Monday") }
                }
                Section("Button and progress") {
                    Button(isDeleted ? "Ticket deleted" : "Delete ticket") {
                        isDeleted = true
                        pop = Pop(
                            "Ticket deleted",
                            systemImage: "trash.fill",
                            tint: .red,
                            action: .init("Undo") {
                                isDeleted = false
                                pop = .success("Ticket restored")
                            },
                            duration: .seconds(6)
                        )
                    }
                    Button("Download") { Task { await download() } }
                }
                Section("Above other screens") {
                    Button("Open a sheet") { isSheetOpen = true }
                }
            }
            .navigationTitle("IslandPop")
        }
        .sheet(isPresented: $isSheetOpen) {
            SheetView(pop: $pop)
        }
        .islandPop($pop)
    }

    private func download() async {
        pop = .loading("Connecting")
        try? await Task.sleep(for: .seconds(2))
        pop = Pop("Downloading map", systemImage: "arrow.down", tint: .blue, activity: .progress(0), duration: nil)
        for step in 1...10 {
            try? await Task.sleep(for: .milliseconds(350))
            pop?.activity = .progress(Double(step) / 10)
        }
        pop = .success("Map downloaded")
    }
}

struct SheetView: View {
    @Binding var pop: Pop?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("This is a sheet")
                .font(.title2.bold())
            Button("Show from the sheet") {
                pop = Pop("Above the sheet", systemImage: "square.stack.fill", tint: .purple, duration: nil)
            }
            Button("Close sheet") { dismiss() }
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
