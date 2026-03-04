//
//  IGNavigationBarModifier.swift
//  Project Dolly
//
//  Custom navigation bar appearance to remove iOS 18 frosted glass containers
//

import SwiftUI
import UIKit

struct IGNavigationBarModifier: ViewModifier {
    init() {
        // Force iOS 15-17 style navigation bar (no frosted containers)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        
        // Remove default button background styles
        let buttonAppearance = UIBarButtonItemAppearance()
        buttonAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.label]
        appearance.buttonAppearance = buttonAppearance
        appearance.doneButtonAppearance = buttonAppearance
        appearance.backButtonAppearance = buttonAppearance
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactScrollEdgeAppearance = appearance
        
        // Increase layout margins to push toolbar items away from edges
        // This creates external padding around the frosted containers
        UINavigationBar.appearance().layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
    }
    
    func body(content: Content) -> some View {
        content
    }
}

extension View {
    func igNavigationBarStyle() -> some View {
        modifier(IGNavigationBarModifier())
    }
}

