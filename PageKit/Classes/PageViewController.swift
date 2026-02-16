//
//  PageViewController.swift
//  PageKit
//
//  Created by plguyim on 01/13/2026.
//  Copyright (c) 2026 plguyim. All rights reserved.
//

import UIKit

public protocol PageViewControllerDataSource: AnyObject {
    
    func pageViewController(_ pageViewController: PageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController?
    
    func pageViewController(_ pageViewController: PageViewController,  viewControllerAfter viewController: UIViewController) -> UIViewController?
    
}

public protocol PageViewControllerDelegate: AnyObject {
    func pageViewControllerDidTransition(_ pageViewController: PageViewController,
                                         withProcess process: CGFloat,
                                         from fromViewController: UIViewController,
                                         to toViewController: UIViewController)
    
    func pageViewControllerWillBeginTransition(_ pageViewController: PageViewController,
                                               from fromViewController: UIViewController,
                                               to toViewController: UIViewController)
    
    func pageViewControllerDidEndTransition(_ pageViewController: PageViewController,
                                            at viewController: UIViewController)
}

extension PageViewControllerDelegate {
    
    public func pageViewControllerDidTransition(_ pageViewController: PageViewController,
                                         withProcess process: CGFloat,
                                         from fromViewController: UIViewController,
                                         to toViewController: UIViewController) {}
    
    public func pageViewControllerWillBeginTransition(_ pageViewController: PageViewController,
                                               from fromViewController: UIViewController,
                                               to toViewController: UIViewController) {}
    
    public func pageViewControllerDidEndTransition(_ pageViewController: PageViewController,
                                            at viewController: UIViewController) {}
    
}

open class PageViewController: UIViewController {
    
    public let config: Configuration
    private let pages: Pages
    private let scrollView: UIScrollView
    
    weak open var dataSource: PageViewControllerDataSource?
    weak open var delegate: PageViewControllerDelegate?
        
    public init(configuration: Configuration) {
        self.config = configuration
        self.pages = Pages()
        self.scrollView = UIScrollView(frame: .zero)
        
        super.init(nibName: nil, bundle: nil)
        
        pages.previous.getViewController = { [unowned self] in
            return self.viewController(before: self.pages.current.viewController)
        }
        
        pages.next.getViewController = { [unowned self] in
            return self.viewController(after: self.pages.current.viewController)
        }
    }
    
    public convenience init() {
        let configuration = Configuration()
        self.init(configuration: configuration)
    }
    
    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public func cleanup() {
        pages.cleanup()
    }
    
    public func setViewController(_ viewController: UIViewController) {
        
        let isNotFirstLoad = pages.current.isLoaded
        
        cleanup()
        
        pages.current.loadViewController(viewController: viewController)
        loadViewController(viewController: viewController)
        
        if isNotFirstLoad {
            pages.current.didAppear(animated: false)
        }
        
        view.setNeedsLayout()
    }
    
//    deinit {
//        print("PageViewController has been deinit.")
//    }
}

extension PageViewController {
    
    public struct Configuration {
        
        public var backgroundColor: UIColor = .white
        
        public var pageSpacing: CGFloat = 0.0
        
        public var showsVerticalScrollIndicator: Bool = false
        
        public var showsHorizontalScrollIndicator: Bool = false
        
        public var alwaysBounceHorizontal: Bool = true
        
        public init() { }
    }
    
    private struct Pages {
            
        let previous: Page
        let current: Page
        let next: Page
        
        init() {
            self.previous = Page()
            self.current = Page()
            self.next = Page()
        }
        
        func movePosition(of page: Page, to targetPage: Page) {
            targetPage.state = page.state
            targetPage.appearance = page.appearance
            
            page.state = .initial
            page.appearance = .initial
        }
        
        func cleanup() {
            previous.unloadViewController()
            current.unloadViewController()
            next.unloadViewController()
            
            previous.restore()
            current.restore()
            next.restore()
        }
        
        func isBeyondPrevious(with offsetX: CGFloat) -> Bool {
            guard previous.isLoaded else {
                return false
            }
            
            if offsetX < previous.minX! {
                return true
            }
            
            return false
        }
        
        func isBeyoundNext(with offsetX: CGFloat) -> Bool {
            guard next.isLoaded else {
                return false
            }
            
            if offsetX > next.minX! {
                return true
            }
            
            return false
        }
    }
    
    private class Page {
        
        typealias GetViewControllerHandler = () -> UIViewController?
        typealias CompletionHandler = (UIViewController?) -> Void
        
        enum State {
            case initial
            case none
            case loaded(viewController: UIViewController)
        }
        
        enum Appearance {
            case initial
            case ready
            case willAppear
            case didAppear
            case willDisappear
            case didDisappear
        }
        
        weak var pageViewController: PageViewController?
        
        var state: State = .initial
        var appearance: Appearance = .initial
        
        var viewController: UIViewController? {
            if case .loaded(let viewController) = state {
                return viewController
            }
            return nil
        }
        
        var getViewController: GetViewControllerHandler?
        
        var isLoaded: Bool {
            if case .loaded = state {
                return true
            }
            
            return false
        }
        
        var minX: CGFloat? {
            return self.viewController?.view.frame.minX
        }
        
        var maxX: CGFloat? {
            return self.viewController?.view.frame.maxX
        }
        
        func restore() {
            state = .initial
            appearance = .initial
        }
        
        func loadViewController(viewController: UIViewController, appearance: Appearance = .initial) {
            restore()
            
            self.state = .loaded(viewController: viewController)
            self.appearance = appearance
        }
        
        func loadViewController(completion: CompletionHandler? = nil) {
            restore()
            
            if let viewController = getViewController?() {
                self.state = .loaded(viewController: viewController)
                if let completion = completion {
                    completion(viewController)
                }
            } else {
                self.state = .none
                if let completion = completion {
                    completion(nil)
                }
            }
            
            self.appearance = .ready
        }
        
        func unloadViewController(completion: CompletionHandler? = nil) {
            guard case .loaded(let viewController) = state else {
                return
            }
            
            restore()
            
            viewController.view.removeFromSuperview()
            viewController.removeFromParentViewController()
            viewController.didMove(toParentViewController: nil)
            
            if let completion = completion {
                completion(viewController)
            }

        }
        
        func willAppear(animated: Bool = false) {
            guard isLoaded else {
                return
            }
            
            if appearance != .willAppear  {
                appearance = .willAppear
                viewController!.beginAppearanceTransition(true, animated: animated)
            }
        }
        
        func didDisappear(animated: Bool = false) {
            guard isLoaded, appearance != .ready else {
                return
            }
            
            if appearance != .didDisappear {
                if appearance != .willDisappear {
                    viewController!.beginAppearanceTransition(false, animated: animated)
                }
                
                appearance = .didDisappear
                viewController!.endAppearanceTransition()
            }
        }
        
        func willDisappear(animated: Bool = false) {
            guard isLoaded else {
                return
            }
                        
            if [.didAppear, .willAppear].contains(appearance) {
                appearance = .willDisappear
                viewController!.beginAppearanceTransition(false, animated: animated)
            }
        }
        
        func didAppear(animated: Bool = false) {
            guard isLoaded else {
                return
            }
            
            if appearance != .didAppear {
                                
                if [.willDisappear, .didDisappear, .initial].contains(appearance) {
                    viewController!.beginAppearanceTransition(true, animated: animated)
                }
                
                appearance = .didAppear
                viewController!.endAppearanceTransition()
            }
            
        }
        
    }
}


extension PageViewController {
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        view.clipsToBounds = true
        
        scrollView.delegate = self
        scrollView.isPagingEnabled = true
        scrollView.bounces = true
        
        scrollView.alwaysBounceHorizontal = config.alwaysBounceHorizontal
        scrollView.showsVerticalScrollIndicator = config.showsVerticalScrollIndicator
        scrollView.showsHorizontalScrollIndicator = config.showsHorizontalScrollIndicator
        scrollView.backgroundColor = config.backgroundColor
        
        view.addSubview(scrollView)
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
                
        pages.current.willAppear(animated: animated)
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        pages.current.didAppear(animated: animated)
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        pages.current.willDisappear(animated: animated)
    }
    
    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        pages.current.didDisappear(animated: animated)
    }
    
    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        guard case .loaded(let viewController) = pages.current.state else {
            return
        }
        
        scrollView.frame = CGRect(x: 0,
                                  y: 0,
                                  width: pageWidth,
                                  height: frameHeight)
        
        scrollView.contentSize = CGSize(width: pageWidth * 3, height: frameHeight)
        scrollView.contentOffset = CGPoint(x: pageWidth, y: 0)
        
        viewController.view.frame = CGRect(x: pageWidth,
                                           y: 0,
                                           width: frameWidth,
                                           height: frameHeight)
    }
    
    public override var shouldAutomaticallyForwardAppearanceMethods: Bool {
        return false
    }
    
}

extension PageViewController {
    
    private var frameWidth: CGFloat {
        return view.frame.width
    }
    
    private var frameHeight: CGFloat {
        return view.frame.height
    }
    
    private var pageWidth: CGFloat {
        return view.frame.width + config.pageSpacing
    }
    
    private var pageHeight: CGFloat {
        return view.frame.height
    }
    
}

extension PageViewController {
    
    private func viewController(before viewController: UIViewController?) -> UIViewController? {
        guard let viewController = viewController else {
            return nil
        }
        
        return self.dataSource?.pageViewController(self, viewControllerBefore: viewController)
    }
    
    private func viewController(after viewController: UIViewController?) -> UIViewController? {
        guard let viewController = viewController else {
            return nil
        }
        
        return self.dataSource?.pageViewController(self, viewControllerAfter: viewController)
    }
    
    private func loadViewController(viewController: UIViewController?) {
        guard let viewController = viewController else {
            return
        }
        
        if self.childViewControllers.contains(viewController) {
            return
        }
        
        addChildViewController(viewController)
        scrollView.addSubview(viewController.view)
        viewController.didMove(toParentViewController: self)
    }
    
    private func unloadViewController(viewController: UIViewController?) {
        guard let viewController = viewController else {
            return
        }
        
        viewController.view.removeFromSuperview()
        viewController.removeFromParentViewController()
        viewController.didMove(toParentViewController: nil)
    }
    
    private func formatPCNFrame(withOffset offset:CGFloat) {
        
        guard pages.current.isLoaded else {
            return
        }
        
        let pageSpacing = config.pageSpacing
        
        if pages.previous.isLoaded {
            pages.previous.viewController!.view.frame = CGRect(x: 0,
                                                               y: 0,
                                                               width: frameWidth,
                                                               height: frameHeight)
            pages.current.viewController!.view.frame = CGRect(x: pages.previous.maxX! + pageSpacing,
                                                              y: 0,
                                                              width: frameWidth,
                                                              height: frameHeight)
        } else {
            pages.current.viewController!.view.frame = CGRect(x: 0,
                                                              y: 0,
                                                              width: frameWidth,
                                                              height: frameHeight)
        }
        
        // set contentOffset
        scrollView.contentOffset = CGPoint(x: pages.current.minX! + offset, y: 0)
        
        if pages.next.isLoaded {
            pages.next.viewController!.view.frame = CGRect(x: pages.current.maxX! + pageSpacing,
                                                           y: 0,
                                                           width: frameWidth,
                                                           height: frameHeight)
            scrollView.contentSize = CGSize(width: pages.next.maxX! + pageSpacing,
                                            height: frameHeight)
        } else {
            scrollView.contentSize = CGSize(width: pages.current.maxX! + pageSpacing,
                                            height: frameHeight)
        }
        
    }
    
    internal func formatPositionToPrevious() {
        
        pages.next.unloadViewController()
        
        pages.movePosition(of: pages.current, to: pages.next)
        pages.movePosition(of: pages.previous, to: pages.current)
        
        pages.previous.loadViewController { viewController in
            self.loadViewController(viewController: viewController)
        }
    }
    
    internal func formatPositionToNext() {
        
        pages.previous.unloadViewController()
        
        pages.movePosition(of: pages.current, to: pages.previous)
        pages.movePosition(of: pages.next, to: pages.current)
        
        pages.next.loadViewController { viewController in
            self.loadViewController(viewController: viewController)
        }
    }
    
}

extension PageViewController: UIScrollViewDelegate {
    
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        
        if pages.current.isLoaded {
            
            if case .initial = pages.previous.state, case .initial = pages.next.state {
                                
                pages.previous.loadViewController { viewController in
                    self.loadViewController(viewController: viewController)
                }
                pages.next.loadViewController { viewController in
                    self.loadViewController(viewController: viewController)
                }
                
                formatPCNFrame(withOffset: 0)
            }
        }
    }
    
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
        guard (scrollView.isTracking || scrollView.isDecelerating)
        else {
            return
        }
                        
        if pages.isBeyondPrevious(with: scrollView.contentOffset.x) {
            
            self.delegate?.pageViewControllerDidTransition(self,
                                                           withProcess: 1.0,
                                                           from: pages.current.viewController!,
                                                           to: pages.previous.viewController!)
            
            let offset = scrollView.contentOffset.x-pages.previous.minX!
            formatPositionToPrevious()
            formatPCNFrame(withOffset: offset)

        } else if pages.isBeyoundNext(with: scrollView.contentOffset.x-config.pageSpacing) {

            self.delegate?.pageViewControllerDidTransition(self,
                                                           withProcess: 1.0,
                                                           from: pages.current.viewController!,
                                                           to: pages.next.viewController!)
            
            let offset = scrollView.contentOffset.x-pages.current.maxX!
            formatPositionToNext()
            formatPCNFrame(withOffset: offset)
        }
        
        let process = (scrollView.contentOffset.x-pages.current.minX!) / pageWidth
        
        if process < 0 {
            
            if pages.previous.isLoaded {
                                
                if pages.previous.appearance != .willAppear {
                    self.delegate?.pageViewControllerWillBeginTransition(self,
                                                                         from: pages.current.viewController!,
                                                                         to: pages.previous.viewController!)
                }
                
                self.delegate?.pageViewControllerDidTransition(self,
                                                               withProcess: min(1.0, abs(process)),
                                                               from: pages.current.viewController!,
                                                               to: pages.previous.viewController!)
                
                pages.previous.willAppear()
                pages.current.willDisappear()
                pages.next.didDisappear()
                
            }
            
        } else if process > 0 {
            
            if pages.next.isLoaded {
                
                if pages.next.appearance != .willAppear {
                    self.delegate?.pageViewControllerWillBeginTransition(self,
                                                                         from: pages.current.viewController!,
                                                                         to: pages.next.viewController!)
                }
                
                self.delegate?.pageViewControllerDidTransition(self,
                                                               withProcess: min(1.0, process),
                                                               from: pages.current.viewController!,
                                                               to: pages.next.viewController!)
                
                pages.next.willAppear()
                pages.current.willDisappear()
                pages.previous.didDisappear()
            }
            
        } else {
            if pages.previous.appearance == .willAppear && pages.previous.isLoaded {
                self.delegate?.pageViewControllerDidTransition(self,
                                                               withProcess: 0.0,
                                                               from: pages.current.viewController!,
                                                               to: pages.previous.viewController!)
                
            } else if pages.next.appearance == .willAppear && pages.next.isLoaded {
                self.delegate?.pageViewControllerDidTransition(self,
                                                               withProcess: 0.0,
                                                               from: pages.current.viewController!,
                                                               to: pages.next.viewController!)
            }
        }
    }
    
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        
        guard pages.current.isLoaded,
              scrollView.isTracking == false
        else {
            return
        }
        
        if scrollView.contentOffset.x < pages.current.minX! {
            
            formatPositionToPrevious()
            formatPCNFrame(withOffset: 0)

        } else if scrollView.contentOffset.x > pages.current.minX! {
            
            formatPositionToNext()
            formatPCNFrame(withOffset: 0)
            
        }
        
        if pages.current.appearance != .didAppear {
            self.delegate?.pageViewControllerDidEndTransition(self,
                                                              at: pages.current.viewController!)
        }
        
        pages.previous.didDisappear(animated: true)
        pages.next.didDisappear(animated: true)
        pages.current.didAppear(animated: true)
                
    }
    
}
