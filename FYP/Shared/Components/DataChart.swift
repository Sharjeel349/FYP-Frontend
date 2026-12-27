import Charts
import SwiftUI

/// Supply samples in display order. X can be a category, a number, or a date.
/// A missing or nonfinite Y value leaves a gap in a line.
struct ChartSample<X: Plottable> {
    let x: X
    let y: Double?
    var accessibilityText: String? = nil
}

enum DataChartStyle {
    case line, bar
}

struct DataChart<X: Plottable>: View {
    let samples: [ChartSample<X>]
    let style: DataChartStyle
    let xLabel: String
    let yLabel: String
    var emptyMessage = "No data to display."

    private struct MarkData: Identifiable {
        let id: Int
        let x: X
        let y: Double
        let segment: Int
        let accessibilityText: String
    }

    private var marks: [MarkData] {
        var segment = 0
        return samples.enumerated().compactMap { index, sample in
            guard let y = sample.y, y.isFinite else {
                // Swift Charts joins points in the same series. Start a new
                // series here so a line cannot bridge a missing reading.
                segment += 1
                return nil
            }
            return MarkData(id: index, x: sample.x, y: y, segment: segment,
                            accessibilityText: sample.accessibilityText ?? y.formatted())
        }
    }

    var body: some View {
        let values = marks
        if values.isEmpty {
            Text(emptyMessage)
        } else {
            Chart(values) { mark in
                switch style {
                case .line:
                    if let category = mark.x as? String {
                        LineMark(x: .value(xLabel, category), y: .value(yLabel, mark.y),
                                 series: .value("Segment", mark.segment))
                            .symbol(.circle)
                            .accessibilityValue(mark.accessibilityText)
                    } else {
                        LineMark(x: .value(xLabel, mark.x), y: .value(yLabel, mark.y),
                                 series: .value("Segment", mark.segment))
                            .symbol(.circle)
                            .accessibilityValue(mark.accessibilityText)
                    }
                case .bar:
                    BarMark(x: .value(xLabel, mark.x), y: .value(yLabel, mark.y))
                        .accessibilityValue(mark.accessibilityText)
                }
            }
            .chartXAxisLabel(xLabel)
            .chartYAxisLabel(yLabel)
        }
    }
}
