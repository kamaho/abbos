import SwiftUI

struct CalendarGridView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let subscriptions: [Subscription]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let weekdays = ["MAN", "TIR", "ONS", "TOR", "FRE", "LOR", "SON"]

    var body: some View {
        VStack(spacing: 4) {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
            }

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(viewModel.daysInMonth.enumerated()), id: \.offset) { _, date in
                    if let date {
                        DayCellView(
                            date: date,
                            subscriptions: daySubscriptions(for: date),
                            isToday: Calendar.current.isDateInToday(date),
                            isSelected: viewModel.selectedDate.map { Calendar.current.isDate($0, inSameDayAs: date) } ?? false
                        ) {
                            viewModel.selectDate(date)
                        }
                    } else {
                        Color.clear
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .padding(.horizontal, 8)
    }

    private func daySubscriptions(for date: Date) -> [Subscription] {
        viewModel.subscriptions(on: date, from: subscriptions)
    }
}

struct DayCellView: View {
    let date: Date
    let subscriptions: [Subscription]
    let isToday: Bool
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.subheadline)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundStyle(isToday ? .blue : .primary)

                HStack(spacing: 3) {
                    let visible = Array(subscriptions.prefix(3))
                    ForEach(visible, id: \.id) { sub in
                        Circle()
                            .fill(Color(hex: sub.colorHex))
                            .frame(width: 6, height: 6)
                    }

                    if subscriptions.count > 3 {
                        Text("+\(subscriptions.count - 3)")
                            .font(.system(size: 7))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.blue.opacity(0.2) : (subscriptions.isEmpty ? Color(.systemGray6) : Color(.systemGray5)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isToday ? Color.blue : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
