import AppIntents
import SwiftUI
import WidgetKit

// CarPin: CarPlay dashboard'unda sabit duran 3 uygulama paneli.
//
// Sol dikey serit (recent apps) iOS seviyesinde sabitlenemez ve Apple tarafindan
// 3 KATEGORIYE bolunmustur:
//   1. slot = navigasyon  (carplay-maps)      -> Harita, CarVid, Google Maps
//   2. slot = ses         (carplay-audio)      -> Radyo Kedisi, myTuner, Spotify
//   3. slot = sohbet      (carplay-voice...)   -> Gemini, ChatGPT, WhatsApp
// CarPin bu sinirlamayi dolasmak icin dashboard sayfasinda 3 slotlu SABIT bir panel kurar.
//
// URL semalari iPhone'un gercek uygulama listesinden okundu:
//   Apple Harita -> maps://
//   CarVid       -> roveplayer://   (bundle: com.tubo.carplayvideomvp)
//   Gemini       -> googlegemini:// (bundle: com.google.gemini)

struct CarPinIntent: WidgetConfigurationIntent {
    @Parameter(title: "1. Uygulama")
    var first: AppEntity?

    @Parameter(title: "2. Uygulama")
    var second: AppEntity?

    @Parameter(title: "3. Uygulama")
    var third: AppEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Sabit uygulamalar") {
            $first
            $second
            $third
        }
    }
}

struct AppEntity: AppEntity, Identifiable {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Uygulama"
    static var defaultQuery = AppEntityQuery()

    var id: String
    var name: String
    var symbol: String
    var scheme: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: symbol))
    }

    var runURL: URL {
        URL(string: scheme) ?? URL(string: "maps://")!
    }

    static var defaultAppEntity: AppEntity {
        AppEntity(id: "maps", name: "Apple Harita", symbol: "map.fill", scheme: "maps://")
    }
}

struct AppEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [AppEntity] {
        allApps.filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [AppEntity] {
        allApps
    }

    func defaultResult() async -> AppEntity? { AppEntity.defaultAppEntity }

    private var allApps: [AppEntity] {
        [
            AppEntity(id: "maps", name: "Apple Harita", symbol: "map.fill", scheme: "maps://"),
            AppEntity(id: "carvid", name: "CarVid", symbol: "play.rectangle.fill", scheme: "roveplayer://"),
            AppEntity(id: "gemini", name: "Gemini", symbol: "sparkles", scheme: "googlegemini://"),
            AppEntity(id: "chatgpt", name: "ChatGPT", symbol: "bubble.left.fill", scheme: "chatgpt://"),
            AppEntity(id: "googlemaps", name: "Google Maps", symbol: "map", scheme: "comgooglemaps://"),
            AppEntity(id: "radio", name: "Radyo Kedisi", symbol: "dot.radiowaves.left.and.right", scheme: "radyokedisi://"),
            AppEntity(id: "mytuner", name: "myTuner Radio", symbol: "antenna.radiowaves.left.and.right", scheme: "mytunerradio://"),
            AppEntity(id: "spotify", name: "Spotify", symbol: "music.note", scheme: "spotify://"),
            AppEntity(id: "waze", name: "Waze", symbol: "car.fill", scheme: "waze://"),
            AppEntity(id: "phone", name: "Telefon", symbol: "phone.fill", scheme: "tel://"),
            AppEntity(id: "messages", name: "Mesajlar", symbol: "message.fill", scheme: "sms://")
        ]
    }
}

struct CarPinEntry: TimelineEntry {
    let date: Date
    let slots: [AppEntity]
}

struct CarPinProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CarPinEntry {
        CarPinEntry(date: Date(), slots: defaultSlots)
    }

    func snapshot(for configuration: CarPinIntent, in context: Context) async -> CarPinEntry {
        CarPinEntry(date: Date(), slots: slots(from: configuration))
    }

    func timeline(for configuration: CarPinIntent, in context: Context) async -> Timeline<CarPinEntry> {
        let entry = CarPinEntry(date: Date(), slots: slots(from: configuration))
        return Timeline(entries: [entry], policy: .never)
    }

    static let defaultSlots: [AppEntity] = [
        AppEntity(id: "maps", name: "Harita", symbol: "map.fill", scheme: "maps://"),
        AppEntity(id: "carvid", name: "CarVid", symbol: "play.rectangle.fill", scheme: "roveplayer://"),
        AppEntity(id: "gemini", name: "Gemini", symbol: "sparkles", scheme: "googlegemini://")
    ]

    private func slots(from configuration: CarPinIntent) -> [AppEntity] {
        let picked = [configuration.first, configuration.second, configuration.third].compactMap { $0 }
        if picked.isEmpty {
            return Self.defaultSlots
        }
        return Array(picked.prefix(3))
    }
}

struct CarPinWidgetView: View {
    var entry: CarPinEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if family == .systemSmall {
                // CarPlay'daki kucuk widget alani dar: 3 buton dikey siralanir.
                VStack(spacing: 4) {
                    ForEach(entry.slots) { slot in
                        Link(destination: slot.runURL) {
                            HStack(spacing: 5) {
                                Image(systemName: slot.symbol)
                                    .font(.system(size: 13, weight: .bold))
                                Text(slot.name)
                                    .font(.system(size: 10, weight: .semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.vertical, 2)
            } else {
                HStack(spacing: 10) {
                    ForEach(entry.slots) { slot in
                        Link(destination: slot.runURL) {
                            VStack(spacing: 6) {
                                Image(systemName: slot.symbol)
                                    .font(.system(size: 26, weight: .semibold))
                                Text(slot.name)
                                    .font(.caption2.weight(.medium))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
    }
}

struct CarPinWidget: Widget {
    let kind = "CarPinWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: CarPinIntent.self, provider: CarPinProvider()) { entry in
            CarPinWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("CarPin - sabit 3 uygulama")
        .description("CarPlay dashboard'unda sabit kalsin istedigin 3 uygulama icin sabit panel.")
        .supportedFamilies([.systemSmall, .systemMedium])
        // Bu widget arac ekraninda tam kullanilabilir oldugu icin CarPlay'de
        // "disfavored" (optimize edilmemis) olarak isaretlenmemeli.
        .disfavoredLocations([], for: [.systemSmall, .systemMedium])
    }
}

@main
struct CarPinWidgetBundle: WidgetBundle {
    var body: some Widget { CarPinWidget() }
}
