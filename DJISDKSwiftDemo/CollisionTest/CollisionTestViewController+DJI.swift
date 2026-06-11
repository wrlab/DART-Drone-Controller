//
//  CollisionTestViewController+DJI.swift
//  DJISDKSwiftDemo
//
//  Created by KIST on 2023/12/20.
//  Copyright © 2023 DJI. All rights reserved.
//

import Foundation
import DJISDK
import SwiftUI

extension CollisionTestViewController: DJICompassDelegate, DJIFlightControllerDelegate, DJIFlightAssistantDelegate, DJIBatteryDelegate {
    
    func DJISetting() {
        // Grab a reference to the aircraft
        if let aircraft = DJISDKManager.product() as? DJIAircraft {
            
            // Grab a reference to the flight controller
            if let fc = aircraft.flightController {
                
                // Store the flightController
                
                self.flightController = fc
                
                print("We have a reference to the FC")
                // Default the coordinate system to ground
                self.flightController?.rollPitchCoordinateSystem = DJIVirtualStickFlightCoordinateSystem.body
                
                // Default roll/pitch control mode to velocity
                self.flightController?.rollPitchControlMode = DJIVirtualStickRollPitchControlMode.velocity
                
                // Set yaw control modes
                self.flightController?.yawControlMode = DJIVirtualStickYawControlMode.angularVelocity
                
                //                self.flightController?.isVirtualStickAdvancedModeEnabled = true
                
                flightController?.delegate = self
                
                let myKey = DJIFlightControllerKey(param: DJIFlightControllerParamVirtualStickAdvancedControlModeEnabled)!
                
                // 등록된 키에 대한 변화 감지
                let updateBlock: DJIKeyedListenerUpdateBlock = { (oldValue, newValue) in
                    if let oldBoolValue = oldValue?.value as? Bool, let newBoolValue = newValue?.value as? Bool {
                        // oldValue와 newValue가 모두 존재하는 경우
                        self.debugWindowContent.append("Old Value: \(oldBoolValue), New Value: \(newBoolValue)")
                    } else {
                        // oldValue 또는 newValue 중 하나라도 값이 존재하지 않는 경우
                        self.debugWindowContent.append("No value change.")
                    }
                }
                
                DJISDKManager.keyManager()?.startListeningForChanges(on: myKey, withListener: aircraft, andUpdate: updateBlock)
            }
        }
    }
    
    func takeOff() {
        if let fc = self.flightController {
            fc.startTakeoff()
            debugWindowContent.append("Take-off in progress...")
        } else {
            debugWindowContent.append("[ERROR] Drone is not connected")
        }
    }
    
    func land() {
        if let fc = self.flightController {
            fc.startLanding()
            debugWindowContent.append("Landing in progress...")
        } else {
            debugWindowContent.append("[ERROR] Drone is not connected")
        }
    }
    
    // Handles enabling/disabling the virtual sticks
    func toggleVirtualSticks(enabled: Bool) {
        // Let's set the VS mode
        if let fc = self.flightController {
            fc.setVirtualStickModeEnabled(enabled, withCompletion: { (error: Error?) in
                if error != nil {
                    self.debugWindowContent.append("Failed to set Virtual Stick Mode: \(error!.localizedDescription)")
                } else {
                    self.debugWindowContent.append("setVirtualStickModeEnabled(\(enabled))")
                }
            })
        } else {
            self.debugWindowContent.append("[ERROR] Drone is not connected")
        }
    }
    
    func setVirtualStickAdvanced(enabled: Bool) {
        let advancedControlModeKey = DJIFlightControllerKey(param: DJIFlightControllerParamVirtualStickAdvancedControlModeEnabled)
        
        DJISDKManager.keyManager()?.setValue(NSNumber(value: enabled), for: advancedControlModeKey!, withCompletion: { (error) in
            if error != nil {
                self.debugWindowContent.append("Failed to set Virtual Stick Advanced Control Mode: \(error!.localizedDescription)")
            } else {
                self.debugWindowContent.append("Set Virtual Stick Advanced Control Mode: \(enabled ? "Enabled" : "Disabled")")
            }
        })
    }
    
    func setVisionPositioning(enabled: Bool) {
        if let fc = self.flightController {
            fc.setVisionAssistedPositioningEnabled(enabled, withCompletion: { (error: Error?) in
                if error != nil {
                    self.debugWindowContent.append("Failed to set Vision Positioning Mode: \(error!.localizedDescription)")
                } else {
                    self.debugWindowContent.append("setVisionAssistedPositioningEnabled(\(enabled))")
                }
            })
        } else {
            self.debugWindowContent.append("[ERROR] Drone is not connected")
        }
    }
    
    func setCollisionAvoidance(enabled: Bool) {
        if let fc = self.flightController {
            fc.flightAssistant?.setCollisionAvoidanceEnabled(enabled, withCompletion: {(error: Error?) in
                if error != nil {
                    self.debugWindowContent.append("Failed to set Collision Avoidance Mode: \(error!.localizedDescription)")
                } else {
                    self.debugWindowContent.append("setCollisionAvoidanceEnabled(\(enabled))")
                }
            })
        } else {
            self.debugWindowContent.append("[ERROR] Drone is not connected")
        }
    }
    
    
}
