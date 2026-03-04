//
//  RightAddonView.swift
//  Project Dolly
//
//  Instagram Notifications - Right addon components
//  Thumbnails, buttons, and action icons
//

import SwiftUI

// MARK: - Right Addon View

struct RightAddonView: View {
    let addon: RightAddon
    let notification: InstagramNotification
    @State private var isButtonPressed: [String: Bool] = [:]
    
    var body: some View {
        Group {
            switch addon.type {
            case .thumbnail:
                ThumbnailView(
                    notification: notification,
                    content: addon.content
                )
            case .button:
                ButtonView(
                    notification: notification,
                    variation: addon.variations?.first,
                    isButtonPressed: $isButtonPressed
                )
            case .icon:
                IconIndicatorView(notification: notification)
            case .none:
                EmptyView()
            }
        }
    }
}

// MARK: - Thumbnail View

struct ThumbnailView: View {
    let notification: InstagramNotification
    let content: String?
    @State private var isPressed = false
    
    var body: some View {
        Group {
            if let post = notification.post {
                if let uiImage = UIImage(named: post.imageURL) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    // Fallback
                    Rectangle()
                        .fill(IGColor.surfaceEmphasized)
                }
            } else if let story = notification.story {
                if let uiImage = UIImage(named: story.imageURL) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Rectangle()
                        .fill(IGColor.surfaceEmphasized)
                }
            } else {
                Rectangle()
                    .fill(IGColor.surfaceEmphasized)
            }
        }
        .frame(width: 36, height: 49)
        .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.small, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: IGCornerRadius.small, style: .continuous)
                .stroke(IGColor.photoBorder, lineWidth: 0.5)
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onTapGesture {
            withAnimation {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
            }
        }
    }
}

// MARK: - Button View

struct ButtonView: View {
    let notification: InstagramNotification
    let variation: RightAddonVariation?
    @Binding var isButtonPressed: [String: Bool]
    @State private var isDismissPressed = false
    
    var body: some View {
        HStack(spacing: IGSpacing.xsmall) {
            if variation?.buttonType == .single {
                // Single button - Follow, Follow back, Following, or Message
                if let buttons = variation?.buttons, let buttonAction = buttons.first {
                    IGDSButton(
                        label: buttonAction.label,
                        variant: buttonAction.isPrimaryStyle ? .primary : .secondary,
                        size: .small
                    ) {
                        print("Button action: \(buttonAction.rawValue)")
                    }
                }
            } else if variation?.buttonType == .group {
                // Group buttons for multiple actions
                if let buttons = variation?.buttons {
                    ForEach(buttons, id: \.self) { buttonAction in
                        if buttonAction == .dismiss {
                            // Dismiss button - shown as X icon
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(IGColor.textSecondary)
                                .frame(width: IGSpacing.large, height: IGSpacing.large)
                                .scaleEffect(isDismissPressed ? 0.95 : 1.0)
                                .animation(.easeInOut(duration: 0.1), value: isDismissPressed)
                                .onTapGesture {
                                    withAnimation {
                                        isDismissPressed = true
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        withAnimation {
                                            isDismissPressed = false
                                        }
                                    }
                                }
                        } else {
                            IGDSButton(
                                label: buttonAction.label,
                                variant: buttonAction.isPrimaryStyle ? .primary : .secondary,
                                size: .small
                            ) {
                                print("Button action: \(buttonAction.rawValue)")
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Icon Indicator View

struct IconIndicatorView: View {
    let notification: InstagramNotification
    
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(IGColor.textSecondary)
    }
}

// MARK: - IGDS Button Component

enum IGDSButtonVariant {
    case primary
    case secondary
}

enum IGDSButtonSize {
    case small
    case medium
    case large
    
    var height: CGFloat {
        switch self {
        case .small: return 32
        case .medium: return 40
        case .large: return 48
        }
    }
    
    var paddingHorizontal: CGFloat {
        switch self {
        case .small: return 16
        case .medium: return 20
        case .large: return 24
        }
    }
    
    var textSize: CGFloat {
        switch self {
        case .small: return 14
        case .medium: return 16
        case .large: return 18
        }
    }
}

struct IGDSButton: View {
    let label: String
    let variant: IGDSButtonVariant
    let size: IGDSButtonSize
    let action: () -> Void
    @State private var isPressed = false
    
    var backgroundColor: Color {
        switch variant {
        case .primary:
            return IGColor.buttonPrimary
        case .secondary:
            return IGColor.buttonSecondary
        }
    }
    
    var textColor: Color {
        switch variant {
        case .primary:
            return IGColor.textInverse
        case .secondary:
            return IGColor.textPrimary
        }
    }
    
    var body: some View {
        Text(label)
            .font(.system(size: size.textSize, weight: .semibold))
            .foregroundColor(textColor)
            .frame(height: size.height)
            .padding(.horizontal, size.paddingHorizontal)
            .background(backgroundColor)
            .cornerRadius(8)
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
            .onTapGesture {
                withAnimation {
                    isPressed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation {
                        isPressed = false
                    }
                    action()
                }
            }
    }
}



