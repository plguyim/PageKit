//
//  ViewController.swift
//  PageKit
//
//  Created by plguyim on 01/13/2026.
//  Copyright (c) 2026 plguyim. All rights reserved.
//

import UIKit
import SnapKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let presentButton = UIButton(frame: .zero)
        presentButton.backgroundColor = .orange
        presentButton.setTitle("Present", for: .normal)
        presentButton.addTarget(self, action: #selector(presentExample), for: .touchUpInside)
        view.addSubview(presentButton)
        
        presentButton.snp.makeConstraints { make in
            make.width.equalTo(90)
            make.height.equalTo(40)
            make.center.equalTo(view)
        }
    }

}

extension ViewController {
    
    @objc func presentExample(_ sender: UIButton) {
        let viewController = PresentedViewController(nibName: nil, bundle: nil)
        self.present(viewController, animated: true)
//        let viewController = ContentViewController(index: 0)
//        viewController.view.backgroundColor = .cyan
//        self.present(viewController, animated: true)
        
    }
    
}
