//
//  BottomAddonView.swift
//  Project Dolly
//
//  Instagram Notifications - Bottom addon components
//  Inline action bars for comment notifications
//

import SwiftUI

// MARK: - Bottom Addon View

struct BottomAddonView: View {
    let addon: BottomAddon
    let notification: InstagramNotification
    @State private var isLiked: Bool = false
    @State private var likeScale: CGFloat = 1.0
    @State private var actionPressed: ButtonAction? = nil
    
    var body: some View {
        if addon.type == .inlineActionBar, let actions = addon.actions {
            HStack(spacing: 12) {
                ForEach(actions, id: \.self) { action in
                    if action == .like {
                        // Heart icon button
                        Button(action: {
                            // Scale animation
                            withAnimation(.easeOut(duration: 0.15)) {
                                likeScale = 1.2
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                withAnimation(.easeIn(duration: 0.15)) {
                                    likeScale = 1.0
                                }
                            }
                            // Toggle liked state
                            withAnimation {
                                isLiked.toggle()
                            }
                        }) {
                            HStack(spacing: 4) {
                                if isLiked {
                                    if let heartImage = UIImage(named: "heart") {
                                        Image(uiImage: heartImage)
                                            .renderingMode(.template)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 12, height: 12)
                                            .foregroundColor(IGColor.like)
                                    } else {
                                        Image(systemName: "heart.fill")
                                            .font(.system(size: 12))
                                            .foregroundColor(IGColor.like)
                                    }
                                } else {
                                    if let heartOutlineImage = UIImage(named: "heart-outline") {
                                        Image(uiImage: heartOutlineImage)
                                            .renderingMode(.template)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 12, height: 12)
                                            .foregroundColor(IGColor.textSecondary)
                                    } else {
                                        Image(systemName: "heart")
                                            .font(.system(size: 12))
                                            .foregroundColor(IGColor.textSecondary)
                                    }
                                }
                            }
                        }
                        .scaleEffect(likeScale)
                    } else {
                        // Text button
                        Button(action: {
                            withAnimation {
                                actionPressed = action
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation {
                                    actionPressed = nil
                                }
                                print("Action: \(action.rawValue)")
                            }
                        }) {
                            Text(action.label)
                                .font(IGTypography.body2Bold)
                                .foregroundColor(IGColor.textSecondary)
                        }
                        .scaleEffect(actionPressed == action ? 0.95 : 1.0)
                        .animation(.easeInOut(duration: 0.1), value: actionPressed)
                    }
                }
            }
            .padding(.top, IGSpacing.xxsmall)
        }
    }
}


