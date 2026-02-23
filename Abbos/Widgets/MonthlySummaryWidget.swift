import WidgetKit
import SwiftUI

struct MonthlySummaryEntry: TimelineEntry {
    let date: Date
    let monthlyTotal: Decimal
    let activeCount: Int
    let currency: String
    let upcoming: [(name: String, amount: Decimal, date: Date, colorHex: String)]
}

struct MonthlySummaryProvider: TimelineProvider {
    func placeholder(in context: Context) -> MonthlySummaryEntry {
        MonthlySummaryEntry(
            date: .now,
            monthlyTotal: 2450,
            activeCount: 8,
            currency: "NOK",
            upcoming: [
                (name: "Netflix", amount: 119, date: Calendar.current.date(byAdding: .day, value: 2, to: .now)!, colorHex: "#E50914"),
                (name: "Spotify", amount: 119, date: Calendar.current.date(byAdding: .day, value: 5, to: .now)!, colorHex: "#1DB954"),
                (name: "SATS", amount: 599, date: Calendar.current.date(byAdding: .day, value: 8, to: .now)!, colorHex: "#FF6B00"),
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MonthlySummaryEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MonthlySummaryEntry>) -> Void) {
        // In production, read from shared SwiftData via App Group
        let entry = placeholder(in: context)
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct MonthlySummaryWidgetView: View {
    let entry: MonthlySummaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Per maned")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(CurrencyFormatter.formatShort(entry.monthlyTotal, currency: entry.currency))
                        .font(.title2.bold())
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Aktive")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(entry.activeCount)")
                        .font(.title3.bold())
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                ForEach(entry.upcoming, id: \.name) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(hex: item.colorHex))
                            .frame(width: 8, height: 8)

                        Text(item.name)
                            .font(.caption)
                            .lineLimit(1)

                        Spacer()

                        Text(CurrencyFormatter.formatShort(item.amount, currency: entry.currency))
                            .font(.caption.weight(.medium))

                        Text(item.date.relativeNorwegian)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct MonthlySummaryWidget: Widget {
    let kind = "MonthlySummaryWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MonthlySummaryProvider()) { entry in
            MonthlySummaryWidgetView(entry: entry)
        }
        .configurationDisplayName("Manedsoppsummering")
        .description("Total manedskostnad og kommende trekk")
        .supportedFamilies([.systemMedium])
    }
}
