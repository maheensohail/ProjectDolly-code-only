//
//  IGPageScrollView.swift
//  Project Dolly
//
//  UIKit-based horizontal paging scroll view for responsive tab swiping
//

import SwiftUI
import UIKit

/// UIKit-based horizontal scroll view with instant drag response
struct IGPageScrollView<Content: View>: UIViewRepresentable {
    let pageCount: Int
    let pageSpacing: CGFloat
    let cornerRadius: CGFloat
    let content: (Int) -> Content
    @Binding var currentPage: Int
    var onOverscrollLeft: (() -> Void)? = nil
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.isPagingEnabled = false // We'll handle paging manually for spacing
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.bounces = true
        scrollView.delegate = context.coordinator
        scrollView.backgroundColor = .black
        scrollView.contentInsetAdjustmentBehavior = .never
        
        // Match native iOS scroll feel
        scrollView.decelerationRate = .fast // Makes it snap quicker with less friction
        
        // Add container stack view
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = pageSpacing
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
        
        context.coordinator.stackView = stackView
        context.coordinator.scrollView = scrollView
        
        return scrollView
    }
    
    func updateUIView(_ scrollView: UIScrollView, context: Context) {
        let coordinator = context.coordinator
        
        // Update page content if needed
        coordinator.updatePages(pageCount: pageCount, content: content, cornerRadius: cornerRadius)
        
        // Update scroll position if page changed externally
        if coordinator.lastExternalPage != currentPage {
            coordinator.lastExternalPage = currentPage
            let pageWidth = scrollView.bounds.width
            let targetOffset = CGFloat(currentPage) * (pageWidth + pageSpacing)
            
            if scrollView.contentOffset.x != targetOffset {
                UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.85, initialSpringVelocity: 0, options: .curveEaseOut) {
                    scrollView.contentOffset.x = targetOffset
                }
            }
        }
    }
    
    class Coordinator: NSObject, UIScrollViewDelegate {
        var parent: IGPageScrollView
        weak var scrollView: UIScrollView?
        weak var stackView: UIStackView?
        var hostingControllers: [UIHostingController<Content>] = []
        var lastExternalPage: Int = 0
        var isDragging: Bool = false
        
        init(parent: IGPageScrollView) {
            self.parent = parent
            self.lastExternalPage = parent.currentPage
        }
        
        func updatePages(pageCount: Int, content: (Int) -> Content, cornerRadius: CGFloat) {
            guard let stackView = stackView, let scrollView = scrollView else { return }
            
            // Only rebuild if page count changed
            if hostingControllers.count != pageCount {
                // Remove old views
                stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
                hostingControllers.removeAll()
                
                // Create new hosting controllers (lazy loading: only current and adjacent)
                for i in 0..<pageCount {
                    let hostingController = UIHostingController(rootView: content(i))
                    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
                    hostingController.view.backgroundColor = .clear
                    
                    // Apply corner radius
                    hostingController.view.layer.cornerRadius = cornerRadius
                    hostingController.view.layer.cornerCurve = .continuous
                    hostingController.view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
                    hostingController.view.clipsToBounds = true
                    
                    // Hide non-adjacent pages to reduce initial render load
                    if abs(i - parent.currentPage) > 1 {
                        hostingController.view.alpha = 0
                    }
                    
                    // Configure navigation bar margins for this view controller
                    if let navigationBar = hostingController.navigationController?.navigationBar {
                        navigationBar.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
                    }
                    
                    stackView.addArrangedSubview(hostingController.view)
                    hostingControllers.append(hostingController)
                    
                    // Set width constraint
                    hostingController.view.widthAnchor.constraint(equalTo: scrollView.widthAnchor).isActive = true
                }
                
                // Update content size
                let pageWidth = scrollView.bounds.width
                let totalWidth = CGFloat(pageCount) * pageWidth + CGFloat(pageCount - 1) * parent.pageSpacing
                scrollView.contentSize = CGSize(width: totalWidth, height: scrollView.bounds.height)
                
                // Scroll to current page without animation initially
                let targetOffset = CGFloat(parent.currentPage) * (pageWidth + parent.pageSpacing)
                scrollView.contentOffset.x = targetOffset
            }
        }
        
        // MARK: - UIScrollViewDelegate
        
        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            isDragging = true
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            // Show/hide pages based on visibility for performance
            let pageWidth = scrollView.bounds.width
            let fractionalPage = scrollView.contentOffset.x / (pageWidth + parent.pageSpacing)
            let centerPage = Int(round(fractionalPage))
            
            for (index, controller) in hostingControllers.enumerated() {
                let shouldBeVisible = abs(index - centerPage) <= 1
                if shouldBeVisible && controller.view.alpha == 0 {
                    UIView.animate(withDuration: 0.2) {
                        controller.view.alpha = 1
                    }
                } else if !shouldBeVisible && controller.view.alpha == 1 {
                    UIView.animate(withDuration: 0.2) {
                        controller.view.alpha = 0
                    }
                }
            }
        }
        
        func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
            isDragging = false
            
            let pageWidth = scrollView.bounds.width
            let pageWidthWithSpacing = pageWidth + parent.pageSpacing
            let currentOffset = scrollView.contentOffset.x
            let fractionalPage = currentOffset / pageWidthWithSpacing
            
            // Detect overscroll left: user swiped right on the first page
            // velocity.x < 0 means content is moving left (finger swiped right)
            if parent.currentPage == 0 && (currentOffset < -30 || velocity.x < -0.5) {
                // Snap back to page 0
                targetContentOffset.pointee.x = 0
                DispatchQueue.main.async { [weak self] in
                    self?.parent.onOverscrollLeft?()
                }
                return
            }
            
            var targetPage = parent.currentPage
            
            // Fast swipe detection (velocity threshold)
            if abs(velocity.x) > 0.25 {
                if velocity.x > 0 && parent.currentPage < parent.pageCount - 1 {
                    targetPage = parent.currentPage + 1
                } else if velocity.x < 0 && parent.currentPage > 0 {
                    targetPage = parent.currentPage - 1
                }
            }
            // Slow drag past 50% threshold
            else {
                let draggedPage = round(fractionalPage)
                let proposedPage = Int(draggedPage)
                if proposedPage >= 0 && proposedPage < parent.pageCount {
                    targetPage = proposedPage
                }
            }
            
            // Update binding (dispatch to main to avoid state update warnings)
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.parent.currentPage = targetPage
                self.lastExternalPage = targetPage
            }
            
            // Snap to target page
            let targetOffset = CGFloat(targetPage) * pageWidthWithSpacing
            targetContentOffset.pointee.x = targetOffset
        }
        
        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            let pageWidthWithSpacing = scrollView.bounds.width + parent.pageSpacing
            let fractionalPage = scrollView.contentOffset.x / pageWidthWithSpacing
            let newPage = max(0, min(parent.pageCount - 1, Int(round(fractionalPage))))
            
            if newPage != parent.currentPage {
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.parent.currentPage = newPage
                    self.lastExternalPage = newPage
                }
            }
        }

        deinit {
            // Explicitly defined to work around Xcode 26 compiler crash
        }
    }
}

