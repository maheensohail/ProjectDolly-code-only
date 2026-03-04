//
//  IGTabBar.swift
//  Project Dolly
//

import SwiftUI

struct IGTabBar: View {
    @Binding var selected: IGTab

    var body: some View {
        HStack(spacing: 0) {
            tabItem(.home, icon: IGIcon.homeOutline, iconFilled: IGIcon.homeFilled)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            tabItem(.reels, icon: IGIcon.reelsOutline, iconFilled: IGIcon.reelsFilled)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            tabItem(.direct, icon: IGIcon.directOutline, iconFilled: IGIcon.directFilled)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            tabItem(.explore, icon: IGIcon.exploreOutline, iconFilled: IGIcon.exploreFilled)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            tabItem(.profile, icon: IGIcon.profileOutline, iconFilled: IGIcon.profileFilled)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: IGSize.tabBarHeight)
        .background(IGColor.background)
        .overlay(
            Rectangle()
                .fill(IGColor.lineDivider)
                .frame(height: 0.33)
                .frame(maxHeight: .infinity, alignment: .top),
            alignment: .top
        )
        .edgesIgnoringSafeArea(.bottom)
    }

    private func tabItem(_ tab: IGTab, icon: String, iconFilled: String) -> some View {
        Button {
            if selected == tab {
                // Reselect behavior handled by IGAppState.reselect when wired
            }
            selected = tab
        } label: {
            IGIcon.icon(selected == tab ? iconFilled : icon, size: IGSize.iconLarge)
                .foregroundStyle(IGColor.textPrimary)
        }
        .buttonStyle(.plain)
    }
}


