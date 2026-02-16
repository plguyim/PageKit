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

private let startIndex = 1

class PresentedViewController: UIViewController {
    
    let backgroundColors: [UIColor] = [.red, .orange, .green, .blue, .yellow]
    lazy var viewControllers:[UIViewController] = {
        var viewControllers = [UIViewController]()
        for (index, backgroundColor) in backgroundColors.enumerated() {
            let viewController = ContentViewController(index: index)
            viewController.view.backgroundColor = backgroundColor
            viewControllers.append(viewController)
        }
        return viewControllers
    }()
    
    weak var menuView: MenuView?
    weak var pageViewController: PageViewController?
    
    var toVC: UIViewController?
    
    
    var titles: [String] = ["0.red",
                            "1.orange",
                            "2.green",
                            "3.blue",
                            "4.yellow"]
}

extension PresentedViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        let menuView = MenuView(frame: .zero, titles: titles)
        menuView.backgroundColor = .brown
        menuView.delegate = self
        view.addSubview(menuView)
        self.menuView = menuView
                
        menuView.snp.makeConstraints { make in
            make.top.left.right.equalTo(view)
            make.height.equalTo(50)
        }
        
        let pageViewController = PageViewController()
        pageViewController.delegate = self
        pageViewController.dataSource = self
        
        self.addChildViewController(pageViewController)
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParentViewController: self)
        
        self.pageViewController = pageViewController
        
        pageViewController.view.snp.makeConstraints { make in
            make.left.equalTo(view.safeAreaLayoutGuide.snp.left).offset(10)
            make.right.equalTo(view.safeAreaLayoutGuide.snp.right).offset(-10)
            make.top.equalTo(menuView.snp.bottom)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
        
        pageViewController.setViewController(viewControllers[startIndex])
        menuView.start(at: startIndex)
    }
    
}

extension PresentedViewController: PageViewControllerDataSource {
    
    private var isLooped: Bool {
        return false
    }
    
    private func formatedIndex(_ index: Int) -> Int {
        let max = viewControllers.count
        return ((index % max) + max) % max
    }
    
    func pageViewController(_ pageViewController: PageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        let index = viewControllers.firstIndex(of: viewController)!
        
        if isLooped {
            return viewControllers[formatedIndex(index-1)]
        }
        
        if index-1 < 0 {
            return nil
        }
        
        return viewControllers[index-1]
    }
    
    func pageViewController(_ pageViewController: PageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        let index = viewControllers.firstIndex(of: viewController)!
        
        if isLooped {
            return viewControllers[formatedIndex(index+1)]
        }
        
        if index+1 > viewControllers.count-1 {
            return nil
        }
        
        return viewControllers[index+1]
    }
    
}

extension PresentedViewController: PageViewControllerDelegate {
    
    func pageViewControllerWillBeginTransition(_ pageViewController: PageViewController,
                                               from fromViewController: UIViewController,
                                               to toViewController: UIViewController)
    {
        let fromIndex = viewControllers.firstIndex(of: fromViewController)
        let toIndex = viewControllers.firstIndex(of: toViewController)
        
        menuView?.willTransition(from: fromIndex!, to: toIndex!)
        
        self.toVC = toViewController
    }
    
    
    func pageViewControllerDidTransition(_ pageViewController: PageViewController,
                                         withProcess process: CGFloat,
                                         from fromViewController: UIViewController,
                                         to toViewController: UIViewController)
    {
        menuView?.didTransition(with: process)
        
        if toVC != toViewController {
            let fromIndex = viewControllers.firstIndex(of: fromViewController)
            let toIndex = viewControllers.firstIndex(of: toViewController)
            print("######## 不等")
            print("######## process:\(process)")
            print("######## 不等后, from:\(fromIndex), to:\(toIndex)")
        }
    }
    
    func pageViewControllerDidEndTransition(_ pageViewController: PageViewController, at viewController: UIViewController) {
        let index = viewControllers.firstIndex(of: viewController)
        menuView?.didTransitionEnded(at: index!)
    }
    
}

extension PresentedViewController: MenuViewDelegate {
    
    func menuView(_ menuView: MenuView, didSelectedAt index: Int) {
        
        let viewController = viewControllers[index]
        pageViewController?.setViewController(viewController)
        
    }
    
}
