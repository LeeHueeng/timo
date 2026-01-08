//
//  TimoBundle.swift
//  Timo
//
//  Created by hueeng on 1/8/26.
//

import WidgetKit
import SwiftUI

@main
struct TimoBundle: WidgetBundle {
    var body: some Widget {
        Timo()
        TimoControl()
        TimoLiveActivity()
    }
}
