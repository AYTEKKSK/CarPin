import SwiftUI
import UIKit

struct CarPinSlot: Identifiable {
    let id: String
    let symbol: String
    let name: String
    let scheme: String
}

struct ContentView: View {
    private let slots: [CarPinSlot] = [
        CarPinSlot(id: "maps", symbol: "map.fill", name: "Apple Harita", scheme: "maps://"),
        CarPinSlot(id: "carvid", symbol: "play.rectangle.fill", name: "CarVid", scheme: "roveplayer://"),
        CarPinSlot(id: "gemini", symbol: "sparkles", name: "Gemini", scheme: "googlegemini://")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Sabit 3'lu panel") {
                    ForEach(slots) { slot in
                        HStack(spacing: 12) {
                            Image(systemName: slot.symbol)
                                .frame(width: 26)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(slot.name).font(.body.weight(.medium))
                                Text(slot.scheme).font(.caption.monospaced()).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Ac") {
                                if let url = URL(string: slot.scheme) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }

                Section("Widget'i CarPlay'a ekle") {
                    Text("Ayarlar -> Genel -> CarPlay -> Doblo -> Widgets -> Widget Ekle -> CarPin. Widget dashboard'un solunda sabit 3 buton olarak gorunur.")
                        .font(.footnote)
                }

                Section("Not") {
                    Text("CarPlay'da widget'a dokununca CarPin uygulamasi acilir. Apple kurali: CarPlay uygulamasi olmayan bir widget baska uygulamayi dogrudan acamaz; acilan uygulamadan hedefe gecilir.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("CarPin")
        }
    }
}
