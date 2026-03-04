//
//  ScrollViewOffsetReader.swift
//  Project Dolly
//
//  UIKit-based scroll offset tracking for reliable scroll detection
//

import SwiftUI

struct ScrollViewWithOffsetTracking<Content: View>: UIViewControllerRepresentable {
    let content: Content
    @Binding var scrollOffset: CGFloat
    var scrollToTopTrigger: Int = 0  // Optional trigger for scroll-to-top
    
    init(scrollOffset: Binding<CGFloat>, scrollToTopTrigger: Int = 0, @ViewBuilder content: () -> Content) {
        self._scrollOffset = scrollOffset
        self.scrollToTopTrigger = scrollToTopTrigger
        self.content = content()
    }
    
    func makeUIViewController(context: Context) -> UIScrollViewHostingController<Content> {
        let controller = UIScrollViewHostingController(rootView: content, scrollOffset: $scrollOffset)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIScrollViewHostingController<Content>, context: Context) {
        uiViewController.hostingController.rootView = content
        
        // Scroll to top when trigger changes
        if scrollToTopTrigger != context.coordinator.lastScrollTrigger {
            context.coordinator.lastScrollTrigger = scrollToTopTrigger
            uiViewController.scrollToTop(animated: true)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var lastScrollTrigger: Int = 0
    }
}

class UIScrollViewHostingController<Content: View>: UIViewController, UIScrollViewDelegate {
    let hostingController: UIHostingController<Content>
    let scrollView: UIScrollView
    var scrollOffsetBinding: Binding<CGFloat>
    private var lastReportedOffset: CGFloat = 0
    private let offsetThreshold: CGFloat = 5.0  // Only report changes > 5pts to reduce update frequency
    
    init(rootView: Content, scrollOffset: Binding<CGFloat>) {
        self.hostingController = UIHostingController(rootView: rootView)
        self.scrollView = UIScrollView()
        self.scrollOffsetBinding = scrollOffset
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup scroll view
        scrollView.delegate = self
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
        scrollView.clipsToBounds = true
        scrollView.bounces = true
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
        
        // Setup hosting controller - CRITICAL: disable default sizing
        hostingController.view.backgroundColor = .clear
        hostingController.safeAreaRegions = []  // Disable safe area insets
        hostingController.sizingOptions = [.intrinsicContentSize]
        
        addChild(hostingController)
        scrollView.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)
        
        // Layout
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            hostingController.view.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            hostingController.view.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // Ensure scroll starts at top
        scrollView.contentOffset = .zero
        scrollOffsetBinding.wrappedValue = 0
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentOffset = scrollView.contentOffset.y
        
        // Only update binding if offset changed significantly (reduces SwiftUI update frequency)
        if abs(currentOffset - lastReportedOffset) > offsetThreshold {
            lastReportedOffset = currentOffset
            DispatchQueue.main.async {
                self.scrollOffsetBinding.wrappedValue = currentOffset
            }
        }
    }

    func scrollToTop(animated: Bool) {
        scrollView.setContentOffset(.zero, animated: animated)
    }

    deinit {
        // Explicitly defined to work around Xcode 26 compiler crash
    }
}

