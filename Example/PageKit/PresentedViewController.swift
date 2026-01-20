//
//  PresentedViewController.swift
//  PageKit_Example
//
//  Created by plguyim on 2026/1/20.
//  Copyright © 2026 CocoaPods. All rights reserved.
//

import UIKit
import SnapKit
import PageKit

class PresentedViewController: UIViewController {
    
    let backgroundColors:[UIColor] = [.red, .orange, .green, .blue, .yellow]
    lazy var viewControllers:[UIViewController] = {
        var viewControllers = [UIViewController]()
        for (index, backgroundColor) in backgroundColors.enumerated() {
            let viewController = ContentViewController(index: index)
            viewController.view.backgroundColor = backgroundColor
            viewControllers.append(viewController)
        }
        return viewControllers
    }()
    
}

extension PresentedViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .brown
        
        let pageViewController = PageViewController()
        pageViewController.delegate = self
        pageViewController.dataSource = self
        
        self.addChildViewController(pageViewController)
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParentViewController: self)
        
        pageViewController.view.snp.makeConstraints { make in
            make.left.equalTo(view.safeAreaLayoutGuide.snp.left).offset(10)
            make.right.equalTo(view.safeAreaLayoutGuide.snp.right).offset(-10)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
        
        pageViewController.setViewController(viewControllers[2])
    }
    
}

extension PresentedViewController: PageViewControllerDataSource {
    
    func formatedIndex(index: Int) -> Int {
        let max = viewControllers.count
        return ((index % max) + max) % max
    }
    
    func pageViewController(_ pageViewController: PageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        let index = viewControllers.firstIndex(of: viewController)
        return viewControllers[formatedIndex(index: index!-1)]
    }
    
    func pageViewController(_ pageViewController: PageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        let index = viewControllers.firstIndex(of: viewController)
        return viewControllers[formatedIndex(index: index!+1)]
    }
    
}

extension PresentedViewController: PageViewControllerDelegate {
    
//    func pageViewControllerDidTransition(_ pageViewController: PageKit.PageViewController, withProcess process: CGFloat, from fromViewController: UIViewController, to toViewController: UIViewController?) {
//
//    }
//
//    func pageViewControllerWillBeginTransition(_ pageViewController: PageKit.PageViewController, from fromViewController: UIViewController, to toViewController: UIViewController?) {
//
//    }
//
//    func pageViewControllerDidEndTransition(_ pageViewController: PageKit.PageViewController, from fromViewController: UIViewController, to toViewController: UIViewController?) {
//
//    }
    
}
