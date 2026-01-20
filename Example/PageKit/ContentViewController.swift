//
//  ContentViewController.swift
//  PageKit_Example
//
//  Created by plguyim on 2026/1/20.
//  Copyright © 2026 CocoaPods. All rights reserved.
//

import UIKit
import SnapKit

class ContentViewController: UIViewController {
    
    let index:Int
    
    init(index: Int) {
        self.index = index
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        print("\(self) (\(self.index)) has been deinit.")
    }
    
}

extension ContentViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let indexLabel = UILabel(frame: .zero)
        indexLabel.text = String(index)
        indexLabel.font = UIFont.systemFont(ofSize: 30)
        view.addSubview(indexLabel)
        
        indexLabel.snp.makeConstraints { make in
            make.center.equalTo(view)
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        print("\(self) (\(self.index)) will appear:\(animated)")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        print("\(self) (\(self.index)) did appear:\(animated)")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        print("\(self) (\(self.index)) will disappear:\(animated)")
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        print("\(self) (\(self.index)) did disappear:\(animated)")
    }
    
    
}
