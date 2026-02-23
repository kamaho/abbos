import SwiftUI
import SwiftData

struct CalendarView: View {
    @Query private var subscriptions: [Subscription]
    @StateObject private var viewModel = CalendarViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerSection
                legendSection
                CalendarGridView(
                    viewModel: viewModel,
                    subscriptions: subscriptions
                )
                Spacer()
            }
            .background(Color(.systemBackground))
            .navigationTitle("Kalender")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $viewModel.showDayDetail) {
                if let date = viewModel.selectedDate {
                    DayDetailSheet(
                        date: date,
                        subscriptions: viewModel.subscriptions(on: date, from: subscriptions)
                    )
                    .presentationDetents([.medium])
                }
            }
        }
    }

    private var headerSection: some View {
        HStack {
            Button {
                withAnimation { viewModel.goToPreviousMonth() }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
            }

            Spacer()

            Text(viewModel.monthTitle)
                .font(.title2.bold())

            Spacer()

            Button {
                withAnimation { viewModel.goToNextMonth() }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private var legendSection: some View {
        HStack {
            HStack(spacing: 4) {
                Circle()
                    .fill(.orange)
                    .frame(width: 8, height: 8)
                Text("Månedlig")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 4) {
                Circle()
                    .fill(.green)
                    .frame(width: 8, height: 8)
                Text("Årlig")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("Totalt \(CurrencyFormatter.formatShort(viewModel.totalForMonth(subscriptions: subscriptions)))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}
