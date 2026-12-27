import SwiftUI

struct ReportPeriodPicker: View {
    let scope: TrendScope
    @Binding var period: TrendPeriod

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label(scope == .overall ? "All students" : "All advisees", systemImage: "person.2.fill")
                    .foregroundStyle(Color(red: 0.14, green: 0.36, blue: 0.58))
                Spacer()
                DatePicker("Ending", selection: $period.endDate, in: ...Date(), displayedComponents: .date)
                    .fixedSize()
            }
            .font(.subheadline)

            Picker("Period", selection: $period.days) {
                ForEach([7, 30, 90], id: \.self) { days in
                    Text("\(days) days").tag(days)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}
