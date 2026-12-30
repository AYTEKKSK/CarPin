import SwiftUI

struct ContentView: View {
    private let steps: [(String, String, String)] = [
        ("1", "Kisayollar'da 3 kisa yol olustur", "Harita Ac / CarVid Ac / Gemini Ac — her biri tek \"Open App\" aksiyonu."),
        ("2", "Widget'i dashboard'a ekle", "Ayarlar → Genel → CarPlay → aracin → Widgets → CarPin → 3 slotu doldur."),
        ("3", "Serit otomasyonu kur", "Kisayollar → Automation → CarPlay → Connects → Run Immediately → 3 kisa yolu sirayla calistir."),
        ("4", "Istemedigin uygulamalari gizle", "Ayarlar → Genel → CarPlay → aracin → Customize → kirmizi eksi.")
    ]

    private let notes: [String] = [
        "Sol dikey serit iOS'ta \"son kullanilan uygulamalar\" listesidir ve tek tek sabitlenemez. CarPin sabit 3'lu paneli dashboard sayfasinda kurar.",
        "CarPlay otomasyonu (Connects) her baglanti sonrasi 3 uygulamayi sabit sirayla acar; boylece sol serit de her seferinde ayni duzeni gosterir.",
        "Ayarlar → Genel → CarPlay → aracin → Customize ekraninda istemedigin uygulamalari kirmizi eksi ile gizle; seritte yer acan baska uygulama kalmaz.",
        "CarPin'in widget'i dashboard'da gorunur. Fiat Doblo 2025 head unit'inin CarPlay widget desteği ayrıca dogrulanmalidir."
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Kurulum") {
                    ForEach(steps, id: \.0) { number, title, detail in
                        HStack(alignment: .top, spacing: 12) {
                            Text(number)
                                .font(.headline)
                                .frame(width: 22, height: 22)
                                .background(.tint.opacity(0.15), in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(title).font(.body.weight(.medium))
                                Text(detail).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("Notlar") {
                    ForEach(notes, id: \.self) { note in
                        Text(note).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("CarPin")
        }
    }
}
