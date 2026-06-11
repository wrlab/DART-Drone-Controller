//
//  ScanViewController+DJI.swift
//  DJISDKSwiftDemo
//
//  Created by kist on 2023/05/24.
//  Copyright © 2023 DJI. All rights reserved.
//

import Foundation
import DJISDK
import SwiftUI

extension ScanViewController: DJICompassDelegate, DJIFlightControllerDelegate, DJIFlightAssistantDelegate, DJIBatteryDelegate {
    
    func DJISetting() {
        // Grab a reference to the aircraft
        if let aircraft = DJISDKManager.product() as? DJIAircraft {
            
            // Grab a reference to the flight controller
            if let fc = aircraft.flightController {
                
                // Store the flightController
                self.flightController = fc
                
                debugWindow.append("We have a reference to the FC")
                // Default the coordinate system to ground
                self.flightController?.rollPitchCoordinateSystem = DJIVirtualStickFlightCoordinateSystem.body
                
                // Default roll/pitch control mode to velocity
                self.flightController?.rollPitchControlMode = DJIVirtualStickRollPitchControlMode.velocity
                
                // Set yaw control modes
                self.flightController?.yawControlMode = DJIVirtualStickYawControlMode.angularVelocity
                
                //                self.flightController?.isVirtualStickAdvancedModeEnabled = true
                
                flightController?.delegate = self
                flightController?.flightAssistant?.delegate = self
                
                aircraft.battery?.delegate = self
                
                getDJIStatus()
                startListening()
            }
        }
    }
    
    // Handles enabling/disabling the virtual sticks
    func setVirtualSticks(enabled: Bool) {
        // Let's set the VS mode
        self.flightController?.setVirtualStickModeEnabled(enabled, withCompletion: { (error: Error?) in
            if error != nil {
                self.debugWindow.append(error!.localizedDescription)
            }
        })
    }
    
    func setVirtualStickAdvancedControl(enabled: Bool) {
        // DJIFlightControllerKey 사용
        let advancedControlModeKey = DJIFlightControllerKey(param: DJIFlightControllerParamVirtualStickAdvancedControlModeEnabled)
        
        DJISDKManager.keyManager()?.setValue(NSNumber(value: enabled), for: advancedControlModeKey!, withCompletion: { (error) in
            if error != nil {
                self.debugWindow.append(error!.localizedDescription)
            }
        })
    }
    
    func setVisionPositioning(enabled: Bool) {
        
        self.flightController?.setVisionAssistedPositioningEnabled(enabled, withCompletion: { (error: Error?) in
            if error != nil {
                self.debugWindow.append(error!.localizedDescription)
            }
        })
    }
    
    func setCollisionAvoidance(enabled: Bool) {
        
        self.flightController?.flightAssistant?.setCollisionAvoidanceEnabled(enabled, withCompletion: {(error: Error?) in
            if error != nil {
                self.debugWindow.append(error!.localizedDescription)
            }
        })
    }
    
    func startListening() {
        let myKey = DJIFlightControllerKey(param: DJIFlightControllerParamVirtualStickAdvancedControlModeEnabled)!
        
        // 등록된 키에 대한 변화를 감지하기 위해 블록을 정의합니다.
        let updateBlock: DJIKeyedListenerUpdateBlock = { (oldValue, newValue) in
            if let oldBoolValue = oldValue?.value as? Bool, let newBoolValue = newValue?.value as? Bool {
                // oldValue와 newValue가 모두 존재하는 경우
                print("Old Value: \(oldBoolValue), New Value: \(newBoolValue)")
                self.VSAEnabled = newBoolValue
            } else {
                // oldValue 또는 newValue 중 하나라도 값이 존재하지 않는 경우
                print("No value change.")
            }
        }
        
        // 변화를 감지하기 위해 Listener를 등록합니다.
        DJISDKManager.keyManager()?.startListeningForChanges(on: myKey, withListener: DJISDKManager.product(), andUpdate: updateBlock)
    }
    
    
    
    func takeOff() {
        
        var stateMessage = "Button Speed = \(btnSpeed)m/s" +
        "\nMaxSpeed = \(maxSpeed)m/s" +
        "\n" +
        "\n\(virtualStickModeLabel.text!)" +
        "\n\(visionPositioningLabel.text!)" +
        "\n\(collisionAvoidanceLabel.text!)"
        
        var alertController = UIAlertController(title: "Caution!", message: stateMessage, preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: "OK", style: .default) { (_) in
            self.hx = self.cx
            self.hy = self.cy
            self.hz = self.cz + 1.2
            self.hyaw = self.cyaw
            
            self.flightController?.startTakeoff()
            
            self.debugWindow.append("Take-off in progress...")
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { (_) in
            
            self.debugWindow.append("Take-off canceled")
            return
        }
        
        // Status 확인 전 이륙 금지
        if onVisionPositioning == false {
            stateMessage = "Turn on VisionPositioning"
            alertController = UIAlertController(title: "STOP!", message: stateMessage, preferredStyle: .alert)
            
            okAction.isEnabled = false
        }
        
        alertController.addAction(cancelAction)
        alertController.addAction(okAction)
        
        // 현재 화면의 최상위 뷰 컨트롤러를 찾아서 팝업창을 표시
        if let topViewController = UIApplication.shared.windows.first?.rootViewController {
            topViewController.present(alertController, animated: true, completion: nil)
        }
    }
    
    func land() {
        
        self.flightController?.startLanding()
        
    }
    
    func getDJIStatus() {
        
        self.flightController?.getVirtualStickModeEnabled(completion: { (virtualStickEnabled: Bool?, error: Error?) in
            if error != nil {
//                self.VSEnabled = nil
                print(error!)
            } else {
                self.VSEnabled = virtualStickEnabled
            }
        })
        
        let VSAKey = DJIFlightControllerKey(param: DJIFlightControllerParamVirtualStickAdvancedControlModeEnabled)!
        DJISDKManager.keyManager()?.getValueFor(VSAKey, withCompletion: { (value, error) in
            if let value = value?.value as? Bool {
                self.VSAEnabled = value
            }
        })
        
        
        self.flightController?.getVisionAssistedPositioningEnabled(completion: { (visionEnabled: Bool?, error: Error?) in
            if error != nil {
//                self.VPEnabled = nil
                print(error!)
            } else {
                self.onVisionPositioning = visionEnabled!
            }
        })
        
        self.flightController?.flightAssistant?.getCollisionAvoidanceEnabled(completion: { (collisionEnabled: Bool?, error: Error?) in
            if error != nil {
//                self.CAEnabled = nil
                print(error!)
            } else {
                self.onCollisionAvoidance = collisionEnabled!
            }
        })
        
        
    }
    
    func updateGPSLevel(level: Int) {
        for label in GPSLevelView.arrangedSubviews {
            if let label = label as? UILabel {
                label.backgroundColor = (level == 6) ? .black : .white
                label.text = ""
            }
        }

        if level < 6 {
            for i in 0..<level {
                if let label = GPSLevelView.arrangedSubviews[i] as? UILabel {
                    label.backgroundColor = .green
                }
            }

            if level > 0, let firstLabel = GPSLevelView.arrangedSubviews[level - 1] as? UILabel {
                firstLabel.text = "GPS"
            }
        }
    }
    
    func flightController(_ fc: DJIFlightController, didUpdate state: DJIFlightControllerState) {
        
        getDJIStatus()
        
        VPEnabled = state.isVisionPositioningSensorBeingUsed
        
        sateliteLabel.text = "\(state.satelliteCount)"
        
        if state.gpsSignalLevel == .level0 {
            updateGPSLevel(level: 0)
        } else if state.gpsSignalLevel == .level1 {
            updateGPSLevel(level: 1)
        } else if state.gpsSignalLevel == .level2 {
            updateGPSLevel(level: 2)
        } else if state.gpsSignalLevel == .level3 {
            updateGPSLevel(level: 3)
        } else if state.gpsSignalLevel == .level4 {
            updateGPSLevel(level: 4)
        } else if state.gpsSignalLevel == .level5 {
            updateGPSLevel(level: 5)
        } else {
            updateGPSLevel(level: 6)
        }
        
//        testLabel3.text = "Drone height = \(state.ultrasonicHeightInMeters)"
//        testLabel4.text = "Z error = \(Float(state.ultrasonicHeightInMeters) - cz)"
        
    }
    
    func flightAssistant(_ assistant: DJIFlightAssistant, didUpdate state: DJIVisionControlState) {
        CAEnabled = !state.isBraking
    }
    
    func battery(_ battery: DJIBattery, didUpdate state: DJIBatteryState) {
        batteryPercent = state.chargeRemainingInPercent
        var batteryColor: CGColor = UIColor.white.cgColor
        
        if batteryPercent >= 50 { batteryColor = UIColor.green.cgColor }
        else if batteryPercent >= 20 { batteryColor = UIColor.yellow.cgColor }
        else if batteryPercent >= 0 { batteryColor = UIColor.red.cgColor }
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = batteryLabel.bounds
        gradientLayer.colors = [batteryColor, UIColor.white.cgColor]
        gradientLayer.startPoint = CGPoint(x: Double(batteryPercent)/100.0 - 0.001, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: Double(batteryPercent)/100.0 + 0.001, y: 0.5)
        
        let textLayer = CATextLayer()
        textLayer.string = "\(batteryPercent)%"
        textLayer.frame = batteryLabel.bounds
        textLayer.foregroundColor = UIColor.black.cgColor
        textLayer.alignmentMode = .center
        
        batteryLabel.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        batteryLabel.layer.addSublayer(gradientLayer)
        batteryLabel.layer.addSublayer(textLayer)
    }
}
