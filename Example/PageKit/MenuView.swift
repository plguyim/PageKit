//
//  MenuView.swift
//  PageKit_Example
//
//  Created by plguyim on 2026/1/28.
//  Copyright © 2026 CocoaPods. All rights reserved.
//

import UIKit
import QuartzCore.CAMediaTiming
import SnapKit

fileprivate let margin = 8.0
fileprivate let fontSize = 20.0
fileprivate let lineHeight = 5.0
fileprivate let lineWidth = 20.0
fileprivate let menuButtonSpacing = 2.0
fileprivate let animationKey = "UNDERLINE"
fileprivate let animationDuration = 1.0

//UIViewPropertyAnimator

protocol MenuViewDelegate: AnyObject {
    
    func menuView(_ menuView: MenuView, didSelectedAt index:Int)
    
}

class MenuView: UIView {
    
    var titles: [String] {
        didSet {
            setupMenuTitles()
        }
    }
    
    private var menuButtons: [UIButton]
    private let scrollView: UIScrollView
    private let underLineView: UnderLine
    private var currentIndex = -1
    private var animator: UIViewPropertyAnimator?
    private var fromButton: UIButton?
    private var toButton: UIButton?
    
    
    weak var delegate: MenuViewDelegate?
    
    init(frame:CGRect, titles: [String]) {
        self.titles = titles
        self.scrollView = UIScrollView(frame: .zero)
        self.underLineView = UnderLine(frame: .zero)
        
        self.menuButtons = [UIButton]()
        
        
        
        super.init(frame: frame)
        
        setupScrollView()
        setupMenuTitles()
        setupUnderLineView()
        

    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func start(at index: Int) {
        guard isValidIndex(index) else {
            return
        }
        
        currentIndex = index
//        scroll(to: index)
    }
    
    deinit {
        print("deinit menu view")
    }
    
}

extension MenuView {
    
    private func setupScrollView() {
        addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.top.bottom.equalTo(self)
            make.left.equalTo(self).offset(8)
            make.right.equalTo(self).offset(-8)
        }
        
        scrollView.delegate = self
        scrollView.bounces = true
        scrollView.alwaysBounceVertical = false
        scrollView.alwaysBounceHorizontal = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.isScrollEnabled = true
    }
    
    private func setupMenuTitles() {
        guard titles.count > 0 else {
            return
        }
        
        if menuButtons.count > 0 {
            for menuButton in menuButtons {
                menuButton.removeFromSuperview()
            }
        }
        
        self.menuButtons.removeAll()
        
        for title in titles {
            let menuButton = UIButton(type: .custom)
            menuButton.backgroundColor = .blue
            menuButton.setTitle(title, for: .normal)
            menuButton.setTitleColor(.white, for: .normal)
            menuButton.setTitleColor(.red, for: .selected)
            menuButton.titleLabel?.font = UIFont.systemFont(ofSize: fontSize)
            
            menuButton.addTarget(self, action: #selector(didTouchedMenuButton), for: .touchUpInside)
            
            scrollView.addSubview(menuButton)
            menuButtons.append(menuButton)
        }
        
        self.setNeedsLayout()
    }
    
    private func setupUnderLineView() {
        scrollView.addSubview(underLineView)
        
        underLineView.backgroundColor = .red
    }
    
    @objc func didTouchedMenuButton(_ sender:UIButton) {
        let index = self.menuButtons.firstIndex(of: sender)
        if let index = index {
            scroll(to: index)
            self.delegate?.menuView(self, didSelectedAt: index)
        }
    }
    
    private func scroll(to index: Int, animated: Bool = false) {
        guard index < menuButtons.count, index >= 0 else {
            return
        }
        
        let targetMenuButton = menuButtons[index]
        
        underLineView.layer.removeAllAnimations()
        underLineView.frame = CGRect(x: targetMenuButton.frame.midX - 0.5*lineWidth,
                                     y: targetMenuButton.frame.maxY,
                                     width: lineWidth,
                                     height: lineHeight)
        
        scrollView.scrollRectToVisible(targetMenuButton.frame, animated: animated)
    }
    
}

extension MenuView {
    
    override func layoutSubviews() {
        super.layoutSubviews()
                
        var lastMenuButton:UIButton? = nil
        for menuButton in menuButtons {
            
            if let text = menuButton.titleLabel?.text {
                let size = CGSize(width: CGFLOAT_MAX, height: scrollView.frame.height-lineHeight)
                let attribures:[NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: fontSize)]
                let textWidth = text.boundingRect(with: size,
                                                  options: .usesLineFragmentOrigin,
                                                  attributes: attribures,
                                                  context: nil).width
                
                if let lastMenuButton = lastMenuButton {
                    menuButton.frame = CGRect(x: lastMenuButton.frame.maxX + menuButtonSpacing,
                                              y: 0.0,
                                              width: textWidth+2*margin,
                                              height: size.height)
                } else {
                    menuButton.frame = CGRect(x: 0.0,
                                              y: 0.0,
                                              width: textWidth+2*margin,
                                              height: size.height)
                }
                
                lastMenuButton = menuButton
            }
        }
        
        if let width = lastMenuButton?.frame.maxX {
            scrollView.contentSize = CGSize(width: width, height: scrollView.frame.height)
            scroll(to: currentIndex)
        }
    }
    
}

extension MenuView {
    
    func isValidIndex(_ index:Int) -> Bool {
        if index > menuButtons.count-1 {
            return false
        }
        
        if index < 0 {
            return false
        }
        
        return true
    }
    
    func willTransition(from fromIndex: Int, to toIndex:Int) {
        guard isValidIndex(fromIndex), isValidIndex(toIndex) else {
            return
        }
                
//        let fromFrame = menuButtons[fromIndex].frame
//        let toFrame = menuButtons[toIndex].frame
        
        print("### from:\(fromIndex), to:\(toIndex)")
        
        self.fromButton = menuButtons[fromIndex]
        self.toButton = menuButtons[toIndex]
        
    }
    
    func didTransition(with process: CGFloat) {
        guard let fromFrame = fromButton?.frame, let toFrame = toButton?.frame else {
            return
        }
        
        if process <= 0.5 {
            let relativeProcess = 2 * process
            let offsetX = (toFrame.midX - fromFrame.midX) * relativeProcess
            
            if fromFrame.midX < toFrame.midX {
                underLineView.frame = CGRect(x: fromFrame.midX - 0.5*lineWidth,
                                             y: fromFrame.maxY,
                                             width: lineWidth + abs(offsetX),
                                             height: lineHeight)
            } else {
                
                underLineView.frame = CGRect(x: (fromFrame.midX - 0.5*lineWidth) + offsetX,
                                             y: fromFrame.maxY,
                                             width: lineWidth + abs(offsetX),
                                             height: lineHeight)
            }
            
            if relativeProcess == 1.0 {
                print("### 0~0.5:")
                print("### frame:\(underLineView.frame)")
                print("### offsetX:\(offsetX)")
            }
            
        } else {

            let relativeProcess = (process - 0.5) * 2
            let offsetX = (toFrame.midX - fromFrame.midX) * relativeProcess
            
            if fromFrame.midX < toFrame.midX {
                let maxX = (toFrame.midX + 0.5*lineWidth)
                let minX = (fromFrame.midX - 0.5*lineWidth) + offsetX
                underLineView.frame = CGRect(x: minX,
                                             y: toFrame.maxY,
                                             width: maxX - minX,
                                             height: lineHeight)
            } else {
                let maxX = (fromFrame.midX + 0.5*lineWidth) + offsetX
                let minX = toFrame.midX - 0.5*lineWidth
                underLineView.frame = CGRect(x: toFrame.midX - 0.5*lineWidth,
                                             y: toFrame.maxY,
                                             width: maxX - minX,
                                             height: lineHeight)
            }
            
            if relativeProcess == 1.0 {
                print("### 0.5~1.0:")
                print("### frame:\(underLineView.frame)")
                print("### offsetX:\(offsetX)")
            }
            
        }
        
    }
    
    func didTransitionEnded(at index:Int) {

        currentIndex = index
        
        print("############# did end at:\(index)")
        print("############# frame:\(underLineView.frame)")
    }
    
}

extension MenuView: UIScrollViewDelegate {
    
    
}

class UnderLine: UIView {
    
    deinit {
        print("under line deinit.")
    }
}
