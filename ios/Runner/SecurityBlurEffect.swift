//
//  SecurityBlurEffect.swift
//  Runner
//
//  Created by 三夜 on 2021/2/9.
//

import Foundation
import UIKit


public class SecurityBlurEffect {
    private static let blurViewTag = 19999

    private class func resolveWindow(_ window: UIWindow?) -> UIWindow? {
        if let window = window {
            return window
        }

        let windowScenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        let preferredScenes = windowScenes.filter {
            $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive
        }

        for scene in preferredScenes + windowScenes {
            if let keyWindow = scene.windows.first(where: \.isKeyWindow) {
                return keyWindow
            }
        }

        return preferredScenes.first?.windows.first ?? windowScenes.first?.windows.first
    }

    class func addBlurEffect(to window: UIWindow? = nil) {
        guard let targetWindow = resolveWindow(window) else {
            return
        }

        if targetWindow.viewWithTag(blurViewTag) != nil {
            return
        }

        let blurEffect = UIBlurEffect(style: UIBlurEffect.Style.regular)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)

        blurEffectView.tag = blurViewTag
        blurEffectView.alpha = 0.99
        blurEffectView.frame = targetWindow.bounds
        blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        targetWindow.backgroundColor = UIColor.clear
        targetWindow.addSubview(blurEffectView)
    }

    class func removeBlurEffect(from window: UIWindow? = nil) {
        guard let targetWindow = resolveWindow(window) else {
            return
        }

        for view in targetWindow.subviews where view.tag == blurViewTag && view is UIVisualEffectView {
            UIView.animate(withDuration: 0.3, animations: {
                view.removeFromSuperview()
            })
        }
    }
}
