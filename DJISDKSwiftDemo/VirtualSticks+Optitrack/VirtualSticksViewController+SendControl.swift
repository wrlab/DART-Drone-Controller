//
//  VirtualSticksViewController+SendControl.swift
//  DJISDKSwiftDemo
//
//  Created by WRL on 2022/12/12.
//  Copyright © 2022 DJI. All rights reserved.
//

import Foundation

extension VirtualSticksViewController{
    
    // Timer loop to send values to the flight controller
    // It's recommend to run this in the iOS simulator to see the x/y/z values printed to the debug window
    @objc func timerLoop() {
        
        // Add velocity to radians before we do any calculation
        radians += velocity
        
        let btn_speed: Float = 0.3
        // Determine the flight mode so we can set the proper values
        switch flightMode {
        case .HOVERING:
            gx_send = 0
            gy_send = 0
            gz_send = 0
            gyaw_send = 0
            x = 0
            y = 0
            z = 0
            yaw = 0
        case .FORWARD:
            x = 0
            y = btn_speed
            z = 0
            yaw = 0
        case .BACK:
            x = 0
            y = -btn_speed
            z = 0
            yaw = 0
        case .RIGHT:
            x = btn_speed
            y = 0
            z = 0
            yaw = 0
        case .LEFT:
            x = -btn_speed
            y = 0
            z = 0
            z = 0
            yaw = 0
        case .UP:
            x = 0
            y = 0
            z = btn_speed
            yaw = 0
        case .DOWN:
            x = 0
            y = 0
            z = -btn_speed
            yaw = 0
        case .TURN_RIGHT:
            x = 0
            y = 0
            z = 0
            yaw = 30
        case .TURN_LEFT:
            x = 0
            y = 0
            z = 0
            yaw = -30
        case .GO:
            gx_send = gx
            gy_send = gy
            gz_send = gz
            gyaw_send = gyaw
            let maxSpeed_z: Float = 0.1 //only for throttle
            let maxSpeed: Float = 0.3
            let goal_nearby: Float = 0.05
            //maxIgain = 0.08
            //maxIgain = (Igain_max.text! as NSString).floatValue
            
            P_x = K_p * dx
            
//            if (x < maxSpeed && x > -maxSpeed){
//                I_x = I_x + K_i * dx * dt
//            }
            I_x = I_x + K_i * dx * dt
            if (I_x > maxIgain){
                I_x = maxIgain
            } else if (I_x < -maxIgain) {
                I_x = -maxIgain
            }
            
            D_x = K_d * (dx - dx_pre) / dt
            dx_pre = dx

            x = P_x + I_x + D_x
            
            if (x > maxSpeed){
                x = maxSpeed
            } else if (x < -maxSpeed){
                x = -maxSpeed
            }

            if (dx < goal_nearby && dx > -goal_nearby){
                x = 0
                P_x = 0
                I_x = 0
                D_x = 0
            }
            
            P_y = K_p * dy
            
//            if (y < maxSpeed && y > -maxSpeed){
//                I_y = I_y + K_i * dy * dt
//            }
            I_y = I_y + K_i * dy * dt
            if (I_y > maxIgain){
                I_y = maxIgain
            } else if (I_y < -maxIgain) {
                I_y = -maxIgain
            }
            
            D_y = K_d * (dy - dy_pre) / dt
            dy_pre = dy

            y = P_y + I_y + D_y
            
            if (y > maxSpeed){
                y = maxSpeed
            } else if (y < -maxSpeed){
                y = -maxSpeed
            }
            
            if (dy < goal_nearby && dy > -goal_nearby){
                y = 0
                P_y = 0
                I_y = 0
                D_y = 0
            }
            
            if dz > 0.1 {
                z = 2 * maxSpeed_z
            } else if dz > 0.025 {
                z = dz * maxSpeed_z * 20
            } else if dz < -0.1 {
                z = -2 * maxSpeed_z
            } else if dz < -0.025 {
                z = dz * maxSpeed_z * 20
            } else {
                z = 0
            }
            
            if dyaw > 10 {
                yaw = 10
            } else if dyaw > 0.5 {
                yaw = dyaw * 1
            } else if dyaw < -10 {
                yaw = -10
            } else if dyaw < -0.5 {
                yaw = dyaw * 1
            } else {
                yaw = 0
            }
            
            case .none:
                break
        }
        
        sendControlData(x: x, y: y, z: z)
    }
    
    func sendControlData(x: Float, y: Float, z: Float) {
        print("Sending x: \(x), y: \(y), z: \(z), yaw: \(yaw)")
        
        // Construct the flight control data object
        var controlData = DJIVirtualStickFlightControlData()
        controlData.verticalThrottle = z //throttle // in m/s
        
        controlData.roll = y //roll
        controlData.pitch = x //pitch
        
        if self.flightController?.rollPitchControlMode == DJIVirtualStickRollPitchControlMode.angle {
            controlData.roll = x //roll
            controlData.pitch = -y //pitch
        }
        
        controlData.yaw = yaw
        finalX.text = "\(x)"
        finalY.text = "\(y)"
        // Send the control data to the FC
        self.flightController?.send(controlData, withCompletion: { (error: Error?) in
            
            // There's an error so let's stop
            if error != nil {
                
                print("Error sending data")
                
                // Disable the timer
                self.timer?.invalidate()
                self.check.text = "Sending Error!!"
            }
        })
    }
}
