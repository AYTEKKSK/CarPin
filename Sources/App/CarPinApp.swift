import SwiftUI

@main
struct CarPinApp: App {
    @StateObject private var store = SlotStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}

final class SlotStore: ObservableObject {
    @Published var slots: [Slot] {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(slots), forKey: "slots") }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "slots"),
           let decoded = try? JSONDecoder().decode([Slot].self, from: data) {
            slots = decoded
        } else {
            slots = [
                Slot(name: "Spotify", url: "spotify:", symbol: "music.note"),
                Slot(name: "Waze", url: "waze://", symbol: "car.fill"),
                Slot(name: "Harita", url: "maps://", symbol: "map.fill")
            ]
        }
    }
}

struct Slot: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var url: String
    var symbol: String
}
