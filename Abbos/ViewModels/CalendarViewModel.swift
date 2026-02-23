import Foundation

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var currentMonth: Date = .now
    @Published var selectedDate: Date?
    @Published var showDayDetail = false

    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "nb_NO")
        formatter.dateFormat = "MMMM, yyyy"
        let result = formatter.string(from: currentMonth)
        return result.prefix(1).uppercased() + result.dropFirst()
    }

    var daysInMonth: [Date?] {
        let calendar = Calendar(identifier: .gregorian)
        guard let range = calendar.range(of: .day, in: .month, for: currentMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))
        else { return [] }

        var weekday = calendar.component(.weekday, from: firstDay)
        // Convert Sunday=1 to Monday-first: Mon=0, Tue=1, ... Sun=6
        weekday = (weekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: weekday)

        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }

        return days
    }

    func goToPreviousMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }

    func goToNextMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }

    func selectDate(_ date: Date) {
        selectedDate = date
        showDayDetail = true
    }

    func subscriptions(on date: Date, from all: [Subscription]) -> [Subscription] {
        let calendar = Calendar.current
        return all.filter { sub in
            guard sub.status == .active else { return false }
            return calendar.isDate(sub.nextPaymentDate, inSameDayAs: date)
        }
    }

    func totalForMonth(subscriptions: [Subscription]) -> Decimal {
        let calendar = Calendar.current
        let active = subscriptions.filter { $0.status == .active }
        return active
            .filter { calendar.isDate($0.nextPaymentDate, equalTo: currentMonth, toGranularity: .month) }
            .reduce(Decimal.zero) { $0 + $1.price }
    }

    func monthlyCount(subscriptions: [Subscription]) -> Int {
        subscriptions.filter { $0.cadence == .monthly && $0.status == .active }.count
    }

    func yearlyCount(subscriptions: [Subscription]) -> Int {
        subscriptions.filter { $0.cadence == .yearly && $0.status == .active }.count
    }
}
