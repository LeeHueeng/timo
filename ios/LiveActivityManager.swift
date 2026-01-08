import Foundation

#if canImport(ActivityKit)
import ActivityKit
#endif

final class LiveActivityManager {
  static let shared = LiveActivityManager()
  private init() {}

  private var currentGoalName: String = "집중 중"
  private var currentGoalId: String = ""
  private var startedAt: Date = Date()

  func start(goalId: String, goalName: String, startedAtIso: String) {
    currentGoalId = goalId
    currentGoalName = goalName
    startedAt = ISO8601DateFormatter().date(from: startedAtIso) ?? Date()

    // iOS 16.2+ Live Activities (ActivityContent API)
    if #available(iOS 16.2, *) {
      #if canImport(ActivityKit)
      do {
        let attributes = TimoTimerAttributes(goalId: goalId, startedAt: startedAt)
        let state = TimoTimerAttributes.ContentState(goalName: goalName)
        let content = ActivityContent(state: state, staleDate: nil)
        _ = try Activity.request(attributes: attributes, content: content, pushType: nil)
      } catch {
        // ignore
      }
      #endif
    }
  }

  func update(goalName: String) {
    currentGoalName = goalName
    if #available(iOS 16.2, *) {
      #if canImport(ActivityKit)
      Task {
        for activity in Activity<TimoTimerAttributes>.activities {
          let state = TimoTimerAttributes.ContentState(goalName: goalName)
          let content = ActivityContent(state: state, staleDate: nil)
          await activity.update(content)
        }
      }
      #endif
    }
  }

  func stop() {
    if #available(iOS 16.2, *) {
      #if canImport(ActivityKit)
      Task {
        for activity in Activity<TimoTimerAttributes>.activities {
          let state = TimoTimerAttributes.ContentState(goalName: currentGoalName)
          let content = ActivityContent(state: state, staleDate: nil)
          await activity.end(content, dismissalPolicy: .immediate)
        }
      }
      #endif
    }
  }
}


