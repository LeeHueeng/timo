//
//  TimoLiveActivityExtensionBundle.swift
//  TimoLiveActivityExtension
//
//  Created by hueeng on 1/8/26.
//

import WidgetKit
import SwiftUI

@main
struct TimoLiveActivityExtensionBundle: WidgetBundle {
    var body: some Widget {
        TimoLiveActivityExtension()
        TimoLiveActivityExtensionControl()
        TimoLiveActivityExtensionLiveActivity()
    }
}
