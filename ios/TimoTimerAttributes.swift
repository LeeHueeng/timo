import Foundation

#if canImport(ActivityKit)
import ActivityKit
#endif

#if canImport(ActivityKit)
@available(iOS 16.2, *)
struct TimoTimerAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var goalName: String
  }

  var goalId: String
  var startedAt: Date
}
#endif


