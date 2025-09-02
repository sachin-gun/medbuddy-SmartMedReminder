//
//  MedBuddyLiveActivity.swift
//  MedBuddy
//
//  Created by Guest User on 2025-08-22.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct MedBuddyAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct MedBuddyLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MedBuddyAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension MedBuddyAttributes {
    fileprivate static var preview: MedBuddyAttributes {
        MedBuddyAttributes(name: "World")
    }
}

extension MedBuddyAttributes.ContentState {
    fileprivate static var smiley: MedBuddyAttributes.ContentState {
        MedBuddyAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: MedBuddyAttributes.ContentState {
         MedBuddyAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: MedBuddyAttributes.preview) {
   MedBuddyLiveActivity()
} contentStates: {
    MedBuddyAttributes.ContentState.smiley
    MedBuddyAttributes.ContentState.starEyes
}
// Widget functionality for MedBuddy
// Live activities and app intents
