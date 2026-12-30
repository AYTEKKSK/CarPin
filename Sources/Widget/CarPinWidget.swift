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
    static var title: LocalizedStringResource = "CarPin"
    static var description = IntentDescription("Sabit kalmasini istedigin 3 uygulamayi sec")

    @Parameter(title: "1. Uygulama")
    var first: CarPinAppEntity?

    @Parameter(title: "2. Uygulama")
    var second: CarPinAppEntity?

    @Parameter(title: "3. Uygulama")
    var third: CarPinAppEntity?

    // parameterSummary, opsiyonel parametrelerde derleyici tarafından
    // "ValueType could not be inferred" hatasi veriyordu; widget ayar ekrani
    // parametreleri yine de tek tek listeler.
}

struct CarPinAppEntity: AppEntity, Identifiable {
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

    static var defaultAppEntity: CarPinAppEntity {
        CarPinAppEntity(id: "maps", name: "Apple Harita", symbol: "map.fill", scheme: "maps://")
    }
}

struct AppEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [CarPinAppEntity] {
        allApps.filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [CarPinAppEntity] {
        allApps
    }

    func defaultResult() async -> CarPinAppEntity? { CarPinAppEntity.defaultAppEntity }

    private var allApps: [CarPinAppEntity] {
        [
            CarPinAppEntity(id: "maps", name: "Apple Harita", symbol: "map.fill", scheme: "maps://"),
            CarPinAppEntity(id: "carvid", name: "CarVid", symbol: "play.rectangle.fill", scheme: "roveplayer://"),
            CarPinAppEntity(id: "gemini", name: "Gemini", symbol: "sparkles", scheme: "googlegemini://"),
            CarPinAppEntity(id: "chatgpt", name: "ChatGPT", symbol: "bubble.left.fill", scheme: "chatgpt://"),
            CarPinAppEntity(id: "googlemaps", name: "Google Maps", symbol: "map", scheme: "comgooglemaps://"),
            CarPinAppEntity(id: "radio", name: "Radyo Kedisi", symbol: "dot.radiowaves.left.and.right", scheme: "radyokedisi://"),
            CarPinAppEntity(id: "mytuner", name: "myTuner Radio", symbol: "antenna.radiowaves.left.and.right", scheme: "mytunerradio://"),
            CarPinAppEntity(id: "spotify", name: "Spotify", symbol: "music.note", scheme: "spotify://"),
            CarPinAppEntity(id: "waze", name: "Waze", symbol: "car.fill", scheme: "waze://"),
            CarPinAppEntity(id: "phone", name: "Telefon", symbol: "phone.fill", scheme: "tel://"),
            CarPinAppEntity(id: "messages", name: "Mesajlar", symbol: "message.fill", scheme: "sms://")
        ]
    }
}

struct CarPinEntry: TimelineEntry {
    let date: Date
    let slots: [CarPinAppEntity]
}

struct CarPinProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CarPinEntry {
        CarPinEntry(date: Date(), slots: Self.defaultSlots)
    }

    func snapshot(for configuration: CarPinIntent, in context: Context) async -> CarPinEntry {
        CarPinEntry(date: Date(), slots: slots(from: configuration))
    }

    func timeline(for configuration: CarPinIntent, in context: Context) async -> Timeline<CarPinEntry> {
        let entry = CarPinEntry(date: Date(), slots: slots(from: configuration))
        return Timeline(entries: [entry], policy: .never)
    }

    static let defaultSlots: [CarPinAppEntity] = [
        CarPinAppEntity(id: "maps", name: "Harita", symbol: "map.fill", scheme: "maps://"),
        CarPinAppEntity(id: "carvid", name: "CarVid", symbol: "play.rectangle.fill", scheme: "roveplayer://"),
        CarPinAppEntity(id: "gemini", name: "Gemini", symbol: "sparkles", scheme: "googlegemini://")
    ]

    private func slots(from configuration: CarPinIntent) -> [CarPinAppEntity] {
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
    }
}

@main
struct CarPinWidgetBundle: WidgetBundle {
    var body: some Widget { CarPinWidget() }
}
