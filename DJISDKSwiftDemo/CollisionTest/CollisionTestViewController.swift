//
//  CollisionTestViewController.swift
//  DJISDKSwiftDemo
//
//  Created by KIST on 2023/12/20.
//  Copyright © 2023 DJI. All rights reserved.
//

import Foundation

class CollisionTestViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var debugWindow: UILabel!
    var debugWindowContent: [String] = ["", "", "", "", "", "", "", "", ""] {
        didSet {
            if debugWindowContent.count > 10 {
                debugWindowContent.removeFirst()
            }
            debugWindow.text = debugWindowContent.joined(separator: "\n")
        }
    }
    
    @IBOutlet weak var flightModeLabel: UILabel!
    
    @IBAction func buttonTouchDown(_ sender: UIButton) {
        sender.tintColor = UIColor.red
    }
    @IBAction func buttonTouchUp(_ sender: UIButton) {
        sender.tintColor = .link
    }
    
    
    
    
    
    
    // MARK: DJI
    var flightController: DJIFlightController?
    
    // User clicks the enter, exit virtual sticks button
    @IBOutlet weak var enableVirtualStickButton: UIButton!
    @IBOutlet weak var disableVirtualStickButton: UIButton!
    
    @IBAction func enableVirtualSticks(_ sender: UIButton) {
        toggleVirtualSticks(enabled: true)
    }
    @IBAction func disableVirtualSticks(_ sender: UIButton) {
        toggleVirtualSticks(enabled: false)
    }
    
    @IBAction func enableVirtualStickAdvanced(_ sender: Any) {
        setVirtualStickAdvanced(enabled: true)
    }
    
    @IBAction func disableVirtualStickAdvanced(_ sender: Any) {
        setVirtualStickAdvanced(enabled: false)
    }
    
    @IBAction func enableVisionPositioning(_ sender: Any) {
        setVisionPositioning(enabled: true)
    }
    
    @IBAction func disableVisionPositioning(_ sender: Any) {
        setVisionPositioning(enabled: false)
    }
    
    @IBAction func enableCollisionAvoidance(_ sender: Any) {
        setCollisionAvoidance(enabled: true)
    }
    
    @IBAction func disableCollisionAvoidance(_ sender: Any) {
        setCollisionAvoidance(enabled: false)
    }
    
    @IBAction func statusButton(_ sender: Any) {
//        showStatus()
    }
    
    
    @IBAction func takeOffButton(_ sender: UIButton) {
        takeOff()
    }
    @IBAction func landButton(_ sender: UIButton) {
        land()
    }
    
    // MARK: Control
    weak var flightTimer: Timer?
    var setupFlightModeWorkItem: DispatchWorkItem?
    var flightMode: FLIGHT_MODE?
    
    @IBAction func hoveringButton(_ sender: UIButton) {
        hovering()
    }
    
    @IBAction func forwardButton(_ sender: UIButton) {
        forward()
    }
    
    @IBAction func backButton(_ sender: UIButton) {
        back()
    }
    
    @IBAction func rightButton(_ sender: UIButton) {
        right()
    }
    
    @IBAction func leftButton(_ sender: UIButton) {
        left()
    }
    
    @IBAction func upButton(_ sender: UIButton) {
        up()
    }
    
    @IBAction func downButton(_ sender: UIButton) {
        down()
    }
    
    @IBAction func turn_rightButton(_ sender: UIButton) {
        turn_right()
    }
    
    @IBAction func turn_leftButton(_ sender: UIButton) {
        turn_left()
    }
    
    
    
    
    override func viewDidLoad() {
        DJISetting()
        
        debugWindow.numberOfLines = 0
    }
    
}
