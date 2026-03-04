//
//  NavigationBarConfigurator.swift
//  Project Dolly
//
//  Helper to configure navigation bar appearance for each view
//

import SwiftUI
import UIKit

struct NavigationBarConfigurator: UIViewControllerRepresentable {
    var leftMargin: CGFloat = 16
    var rightMargin: CGFloat = 16
    
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // Find the navigation controller
        DispatchQueue.main.async {
            if let navigationController = uiViewController.navigationController {
                // Set layout margins on the navigation bar
                navigationController.navigationBar.layoutMargins = UIEdgeInsets(
                    top: 0,
                    left: leftMargin,
                    bottom: 0,
                    right: rightMargin
                )
                navigationController.navigationBar.directionalLayoutMargins = NSDirectionalEdgeInsets(
                    top: 0,
                    leading: leftMargin,
                    bottom: 0,
                    trailing: rightMargin
                )
                
                // Force layout update
                navigationController.navigationBar.setNeedsLayout()
                navigationController.navigationBar.layoutIfNeeded()
            }
        }
    }
}

extension View {
    func configureNavigationBarMargins(leading: CGFloat = 16, trailing: CGFloat = 16) -> some View {
        background(NavigationBarConfigurator(leftMargin: leading, rightMargin: trailing))
    }
}

