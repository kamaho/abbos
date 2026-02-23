import WidgetKit
import SwiftUI
import SwiftData

struct NextPaymentEntry: TimelineEntry {
    let date: Date
    let subscriptionName: String?
    let amount: Decimal?
    let currency: String
    let paymentDate: Date?
    let colorHex: String
    let iconName: String
}

struct NextPaymentProvider: TimelineProvider {
    func placeholder(in context: Context) -> NextPaymentEntry {
        NextPaymentEntry(
            date: .now,
            subscriptionName: "Netflix",
            amount: 119,
            currency: "NOK",
            paymentDate: Calendar.current.date(byAdding: .day, value: 3, to: .now),
            colorHex: "#E50914",
            iconName: "play.tv"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (NextPaymentEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NextPaymentEntry>) -> Void) {
        let entry: NextPaymentEntry

        // Access shared SwiftData via App Group
        if let subscription = fetchNextSubscription() {
            entry = NextPaymentEntry(
                date: .now,
                subscriptionName: subscription.name,
                amount: subscription.price,
                currency: subscription.currency,
                paymentDate: subscription.nextPaymentDate,
                colorHex: subscription.colorHex,
                iconName: subscription.iconName ?? subscription.category.iconName
            )
        } else {
            entry = NextPaymentEntry(
                date: .now,
                subscriptionName: nil,
                amount: nil,
                currency: "NOK",
                paymentDate: nil,
                colorHex: "#0A84FF",
                iconName: "creditcard"
            )
        }

        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func fetchNextSubscription() -> Subscription? {
        // In production, use shared ModelContainer via App Group
        // let container = try? ModelContainer(for: Subscription.self, configurations: ...)
        // For now, return nil (placeholder will be used)
        return nil
    }
}

struct NextPaymentWidgetView: View {
    let entry: NextPaymentEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: entry.iconName)
                    .font(.caption)
                    .foregroundStyle(Color(hex: entry.colorHex))
                Spacer()
                Image(systemName: "creditcard.and.123")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let name = entry.subscriptionName, let amount = entry.amount {
                Text(name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Text(CurrencyFormatter.formatShort(amount, currency: entry.currency))
                    .font(.title3.bold())

                if let paymentDate = entry.paymentDate {
                    Text(paymentDate.relativeNorwegian)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Ingen abonnementer")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct NextPaymentWidget: Widget {
    let kind = "NextPaymentWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NextPaymentProvider()) { entry in
            NextPaymentWidgetView(entry: entry)
        }
        .configurationDisplayName("Neste trekk")
        .description("Viser ditt neste abonnementstrekk")
        .supportedFamilies([.systemSmall])
    }
}
