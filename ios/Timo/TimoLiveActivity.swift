//
//  TimoLiveActivity.swift
//  Timo
//
//  Created by hueeng on 1/8/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

@available(iOSApplicationExtension 16.2, *)
struct TimoLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimoTimerAttributes.self) { context in
            // Lock screen/banner UI
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.green.opacity(0.9))
                    .frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 2) {
                    Text("집중 중 · \(context.state.goalName)")
                        .font(.headline)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Text("경과")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        // 초 단위로 자연스럽게 올라가게: Date 스타일 .timer 사용
                        Text(context.attributes.startedAt, style: .timer)
                            .font(.subheadline.monospacedDigit())
                    }
                }
                Spacer(minLength: 0)
            }
            // 좌우 여백을 줄여 “필요한 만큼만” 보이게
            .padding(.vertical, 6)
            .padding(.horizontal, 6)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "timer")
                        .font(.headline)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.attributes.startedAt, style: .timer)
                        .font(.subheadline.monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .font(.caption2)
            } compactTrailing: {
                Text(context.attributes.startedAt, style: .timer)
                    .font(.caption2.monospacedDigit())
                    .lineLimit(1)
                    // “필요한 만큼만” 보이도록 폭을 고정(대략 0:00~59:59 대응)
                    .frame(width: 42, alignment: .trailing)
            } minimal: {
                Image(systemName: "timer")
            }
        }
    }
}
