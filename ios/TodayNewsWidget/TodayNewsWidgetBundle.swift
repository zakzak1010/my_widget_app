//
//  TodayNewsWidgetBundle.swift
//  TodayNewsWidget
//
//  Created by Carlos Rivas on 06/10/25.
//

import WidgetKit
import SwiftUI

@main
struct TodayNewsWidgetBundle: WidgetBundle {
    var body: some Widget {
        TodayNewsWidget()
        TodayNewsWidgetControl()
    }
}
