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
    
    weak var titleBar: TitleBar?
    var titleDict: [UIColor: String] = [.red: "0.red",
                                        .orange: "1.orange",
                                        .green: "2.green",
                                        .blue: "3.blue",
                                        .yellow: "4.yellow"]
}

extension PresentedViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        let titleBar = TitleBar(frame: .zero)
        titleBar.backgroundColor = .brown
        view.addSubview(titleBar)
        self.titleBar = titleBar
                
        titleBar.snp.makeConstraints { make in
            make.top.left.right.equalTo(view)
            make.height.equalTo(40)
        }
        
        let pageViewController = PageViewController()
        pageViewController.delegate = self
        pageViewController.dataSource = self
        
        self.addChildViewController(pageViewController)
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParentViewController: self)
        
        pageViewController.view.snp.makeConstraints { make in
            make.left.equalTo(view.safeAreaLayoutGuide.snp.left).offset(10)
            make.right.equalTo(view.safeAreaLayoutGuide.snp.right).offset(-10)
            make.top.equalTo(titleBar.snp.bottom)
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
    
    func pageViewControllerDidTransition(_ pageViewController: PageViewController,
                                         withProcess process: CGFloat,
                                         from fromViewController: UIViewController,
                                         to toViewController: UIViewController?)
    {
        let from = fromViewController as! ContentViewController
        let to = toViewController as? ContentViewController
        
        print("did transition with process:\(process), from:\(from.index), to:\(to?.index ?? -404)")
        
        
    }
    
    func pageViewControllerWillBeginTransition(_ pageViewController: PageViewController,
                                               from fromViewController: UIViewController,
                                               to toViewController: UIViewController?)
    {
        let from = fromViewController as! ContentViewController
        let to = toViewController as? ContentViewController
        
        print("will begin transition from:\(from.index), to:\(to?.index ?? -404)")
    }
    
    func pageViewControllerDidEndTransition(_ pageViewController: PageViewController, at viewController: UIViewController) {
        let viewController = viewController as! ContentViewController
        
        print("did end transition at:\(viewController.index)")
    }
    
}
