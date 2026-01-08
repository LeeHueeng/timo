import ActivityKit
import WidgetKit
import SwiftUI

@available(iOS 16.1, *)
struct TimoLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: TimoTimerAttributes.self) { context in
      // Lock Screen / Banner
      HStack(spacing: 12) {
        Circle()
          .fill(Color.green.opacity(0.9))
          .frame(width: 10, height: 10)
        VStack(alignment: .leading, spacing: 2) {
          Text(context.state.goalName)
            .font(.headline)
            .lineLimit(1)
          Text(timerInterval: context.attributes.startedAt...Date(), countsDown: false)
            .font(.subheadline.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        Spacer()
      }
      .padding(.vertical, 6)
      .padding(.horizontal, 10)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "timer")
            .font(.headline)
        }
        DynamicIslandExpandedRegion(.trailing) {
          Text(timerInterval: context.attributes.startedAt...Date(), countsDown: false)
            .font(.subheadline.monospacedDigit())
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
      } compactLeading: {
        Image(systemName: "timer")
          .font(.caption2)
      } compactTrailing: {
        Text(timerInterval: context.attributes.startedAt...Date(), countsDown: false)
          .font(.caption2.monospacedDigit())
          .lineLimit(1)
          .frame(width: 42, alignment: .trailing)
      } minimal: {
        Image(systemName: "timer")
      }
    }
  }
}

@available(iOS 16.1, *)
struct TimoLiveActivityBundle: WidgetBundle {
  var body: some Widget {
    TimoLiveActivity()
  }
}


