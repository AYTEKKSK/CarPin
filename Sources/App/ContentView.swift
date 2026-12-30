import SwiftUI

struct ContentView: View {
    private let slots: [(String, String, String)] = [
        ("map.fill", "Apple Harita", "maps://"),
        ("play.rectangle.fill", "CarVid", "roveplayer://"),
        ("sparkles", "Gemini", "googlegemini://")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Sabit 3'lu panel") {
                    ForEach(slots, id: \.1) { symbol, name, scheme in
                        HStack(spacing: 12) {
                            Image(systemName: symbol)
                                .frame(width: 26)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(name).font(.body.weight(.medium))
                                Text(scheme).font(.caption.monospaced()).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Ac") {
                                if let u = URL(string: scheme) { UIApplication.shared.open(u) }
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
