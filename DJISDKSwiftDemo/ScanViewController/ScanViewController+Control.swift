//
//  File.swift
//  DJISDKSwiftDemo
//
//  Created by kist on 2023/05/24.
//  Copyright © 2023 DJI. All rights reserved.
//

import Foundation

extension ScanViewController {
    
    func initializeFlightMode() {
        // resetTimer
        print("invalidating")
        flightTimer?.invalidate()
        setupFlightModeWorkItem?.cancel()
        
        I_x = 0
        I_y = 0
        dx_pre = 0
        dy_pre = 0
        vx_pre = 0
        vy_pre = 0
        
        self.flightModeLabel.text = "FlightMode : None"
    }
    
    func setupFlightMode(mode: FLIGHT_MODE2, label: String) {
        initializeFlightMode()
        flightMode = mode
        flightModeLabel.text = "FlightMode : \(label)"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)

        // 1초 뒤에 타이머 중지
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.initializeFlightMode()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }

    func hovering() {
        setupFlightMode(mode: .HOVERING, label: "Hovering")
    }

    func forward() {
        setupFlightMode(mode: .FORWARD, label: "Forward")
    }

    func back() {
        setupFlightMode(mode: .BACK, label: "Back")
    }

    func right() {
        setupFlightMode(mode: .RIGHT, label: "Right")
    }

    func left() {
        setupFlightMode(mode: .LEFT, label: "Left")
    }

    func up() {
        setupFlightMode(mode: .UP, label: "Up")
    }

    func down() {
        setupFlightMode(mode: .DOWN, label: "Down")
    }

    func turn_right() {
        setupFlightMode(mode: .TURN_RIGHT, label: "Turn Right")
    }

    func turn_left() {
        setupFlightMode(mode: .TURN_LEFT, label: "Turn Left")
    }
    
    func go() {
        if  self.KpLabel.backgroundColor == UIColor.red ||
            self.KiLabel.backgroundColor == UIColor.red ||
            self.KdLabel.backgroundColor == UIColor.red ||
            self.i_maxLabel.backgroundColor == UIColor.red ||
            self.goalXLabel.backgroundColor == UIColor.red ||
            self.goalYLabel.backgroundColor == UIColor.red ||
            self.goalZLabel.backgroundColor == UIColor.red ||
            self.goalYawLabel.backgroundColor == UIColor.red {
            
            initializeFlightMode()
            return
        }
        
        initializeFlightMode()
        flightMode = FLIGHT_MODE2.GO
        flightModeLabel.text = "FlightMode : Go"
        
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
    }
    
    func emergencyHovering() {
        initializeFlightMode()
        flightModeLabel.text = "FlightMode : Emergency!"
        
        setVisionPositioning(enabled: true)
        setCollisionAvoidance(enabled: true)
    }
    
    func returnToHome() {
        initializeFlightMode()
        flightMode = FLIGHT_MODE2.RTH
        flightModeLabel.text = "FlightMode : RTH"
        debugWindow.append("[Warning] Battery is low, Return to home")
        
        if let homeX = hx,
           let homeY = hy,
           let homeZ = hz,
           let homeYaw = hyaw {
            
            gx = homeX
            gy = homeY
            gz = homeZ
            gyaw = homeYaw
        } else {
            self.debugWindow.append("home location is not defined")
            return
        }
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(self.timerLoop), userInfo: nil, repeats: true)
        }
    }

    
    

    enum FLIGHT_MODE2 {
        case HOVERING
        case FORWARD
        case BACK
        case RIGHT
        case LEFT
        case UP
        case DOWN
        case TURN_RIGHT
        case TURN_LEFT
        case GO
        case RTH
    }

    @objc func timerLoop() {
        
        // Determine the flight mode so we can set the proper values
        switch flightMode {
        case .HOVERING:
            ctrl_x = 0
            ctrl_y = 0
            ctrl_z = 0
            ctrl_yaw = 0
        case .FORWARD:
            ctrl_x = 0
            ctrl_y = btnSpeed
            ctrl_z = 0
            ctrl_yaw = 0
        case .BACK:
            ctrl_x = 0
            ctrl_y = -btnSpeed
            ctrl_z = 0
            ctrl_yaw = 0
        case .RIGHT:
            ctrl_x = btnSpeed
            ctrl_y = 0
            ctrl_z = 0
            ctrl_yaw = 0
        case .LEFT:
            ctrl_x = -btnSpeed
            ctrl_y = 0
            ctrl_z = 0
            ctrl_yaw = 0
        case .UP:
            ctrl_x = 0
            ctrl_y = 0
            ctrl_z = btnSpeed
            ctrl_yaw = 0
        case .DOWN:
            ctrl_x = 0
            ctrl_y = 0
            ctrl_z = -btnSpeed
            ctrl_yaw = 0
        case .TURN_RIGHT:
            ctrl_x = 0
            ctrl_y = 0
            ctrl_z = 0
            ctrl_yaw = 30
        case .TURN_LEFT:
            ctrl_x = 0
            ctrl_y = 0
            ctrl_z = 0
            ctrl_yaw = -30
        case .GO:
            if batteryPercent <= 15 {
                returnToHome()
            }
            control2()
        case .RTH:
            control2()
            
        case .none:
            break
        }

        sendControlData(x: ctrl_x, y: ctrl_y, z: ctrl_z, yaw: ctrl_yaw)
    }
    
    func normalizeAngle(_ angle: Float) -> Float {
        var normalizedAngle = angle
        
        if angle >= 180 {
            normalizedAngle -= 360
        } else if angle <= -180 {
            normalizedAngle += 360
        }
        
        return normalizedAngle
    }
    
    func PIDcontrol() {
        
        // Calculate ctrl_x
//        P_x = Kp * dx
        P_x = tanh(dx/Kp) * maxSpeed
        
        I_x = I_x + Ki * dx * dt
        if (I_x > i_max){
            I_x = i_max
        } else if (I_x < -i_max) {
            I_x = -i_max
        }
        
        // 이인환 아이디어
//        var ax = (dx - dx_pre) / dt - vx_pre
//        D_x = Kd * ax
//        vx_pre = (dx - dx_pre) / dt
        
        D_x = Kd * (dx - dx_pre) / dt
        
        dx_pre = dx

        ctrl_x = P_x + I_x + D_x
        
        if (ctrl_x > maxSpeed){
            ctrl_x = maxSpeed
        } else if (ctrl_x < -maxSpeed){
            ctrl_x = -maxSpeed
        }
        
        // Calculate ctrl_y
//        P_y = Kp * dy
        P_y = tanh(dy/Kp) * maxSpeed
        
        I_y = I_y + Ki * dy * dt
        if (I_y > i_max){
            I_y = i_max
        } else if (I_y < -i_max) {
            I_y = -i_max
        }
        
        // 이인환 아이디어
//        var ay = (dy - dy_pre) / dt - vy_pre
//        D_y = Kd * ay
//        vy_pre = (dy - dy_pre) / dt
        
        D_y = Kd * (dy - dy_pre) / dt
        
        dy_pre = dy

        ctrl_y = P_y + I_y + D_y
        
        if (ctrl_y > maxSpeed){
            ctrl_y = maxSpeed
        } else if (ctrl_y < -maxSpeed){
            ctrl_y = -maxSpeed
        }
        
        // Calculate ctrl_z
        let maxZSpeed: Float = 0.2 // only for throttle
        
        if dz > 0.1 {
            ctrl_z = maxZSpeed
        } else if dz > 0.025 {
            ctrl_z = maxZSpeed / 0.1 * dz
        } else if dz < -0.1 {
            ctrl_z = -maxZSpeed
        } else if dz < -0.025 {
            ctrl_z = maxZSpeed / 0.1 * dz
        } else {
            ctrl_z = 0
        }
        
        // Calculate ctrl_yaw
        if dyaw > 10 {
            ctrl_yaw = 20
        } else if dyaw > 0.5 {
            ctrl_yaw = dyaw * 2
        } else if dyaw < -10 {
            ctrl_yaw = -20
        } else if dyaw < -0.5 {
            ctrl_yaw = dyaw * 2
        } else {
            ctrl_yaw = 0
        }
    }
    
    func controlTanh(d: Float, bl: Float) -> Float {
        var ctrl: Float?
        
        if d >= bl / 2.0 {
            ctrl = fabsf((maxSpeed - minSpeed) * tanhf(scaleFactor * (d - bl))) + minSpeed
        } else if d < bl / 2.0 {
            ctrl = maxSpeed * tanhf(scaleFactor * d)
        }
        
        return ctrl!
    }
    
    func controlLinear(d: Float, bl: Float) -> Float {
        var ctrl: Float?
        // 뒤의 -minSpeed가 도착지점의 min_Speed
        // 뒤의 -minSpeed에 배율을 적용하면 됨 ex) -(minSpeed / 4)
        let half = bl / 4.0 / maxSpeed * (2 * maxSpeed + minSpeed / 2 - minSpeed / 2)
        
        if bl > 0.4 {
            if d < half {
                ctrl = 2 * maxSpeed / bl * d + minSpeed / 2
            } else {
                ctrl = -2 * maxSpeed / bl * (d - bl) + minSpeed / 2
            }
        } else {
            if d < half {
                ctrl = 4 * maxSpeed * d + minSpeed / 2
            } else {
                ctrl = -4 * maxSpeed * (d - bl) + minSpeed / 2
            }
        }
        
        return ctrl!
    }
    
    // tanh(x) 공식 사용
    func control2() {
        dist = powf(dx*dx + dy*dy + dz*dz, 1/2)
        
        if bl < 0.4 {
            minSpeed = 0.05
            maxSpeed = 0.3
            scaleFactor = 4.0
        } else {
            minSpeed = minSpeedParam
            maxSpeed = maxSpeedParam
            scaleFactor = scaleFactorParam
        }
        
        let curr_speed = controlTanh(d: dist, bl: bl)
        
        let norm_x = dist > 1e-4 ? dx / dist : 0.0
        let norm_y = dist > 1e-4 ? dy / dist : 0.0
        let norm_z = dist > 1e-4 ? dz / dist : 0.0
       
        ctrl_x = norm_x * curr_speed
        ctrl_y = norm_y * curr_speed
        ctrl_z = norm_z * curr_speed
        
        let totalYaw = normalizeAngle(gyaw - startYaw)
        
        var goalCyaw = normalizeAngle(startYaw + totalYaw * ((bl - dist) / bl))
        if abs(gyaw - goalCyaw) < 10.0 || bl < 0.4 {
            goalCyaw = gyaw
        }
        
        let distCyaw = normalizeAngle(goalCyaw - cyaw)
        
//        if abs(distCyaw) < 5.0 || bl < 0.4 {
//            ctrl_yaw = distCyaw * 2.0
//        } else {
//            ctrl_yaw = distCyaw * 6.0
//        }
        ctrl_yaw = distCyaw * 2.0
        
        if abs(ctrl_yaw) > MAX_YAW {
            ctrl_yaw = MAX_YAW * (ctrl_yaw > 0 ? 1.0 : -1.0)
            if bl < 0.4 {
                ctrl_yaw = abs(ctrl_yaw)
            }
        }
        
        if wayPointMode == true {
            if dist < 0.1 && abs(dyaw) < 3.0 {
                startYaw = cyaw
                wayPointIndex = (wayPointIndex + 1) % waypoints.count
                debugWindow.append("way point = \(wayPointIndex)")
            }
        }
    }
    
    // RTH Control
    func control3() {
        dist = powf(dx*dx + dy*dy + dz*dz, 1/2)
        if dist < 0.05 && abs(dyaw) < 0.25 {
            initializeFlightMode()
            land()
        }
        
        let curr_speed = controlTanh(d: dist, bl: bl)
        
        let norm_x = dist > 1e-4 ? dx / dist : 0.0
        let norm_y = dist > 1e-4 ? dy / dist : 0.0
        let norm_z = dist > 1e-4 ? dz / dist : 0.0
       
        ctrl_x = norm_x * curr_speed
        ctrl_y = norm_y * curr_speed
        ctrl_z = norm_z * curr_speed
        
        // Calculate ctrl_yaw
        if dyaw > 10 {
            ctrl_yaw = 10
        } else if dyaw > 0.25 {
            ctrl_yaw = dyaw
        } else if dyaw < -10 {
            ctrl_yaw = -10
        } else if dyaw < -0.25 {
            ctrl_yaw = dyaw
        } else {
            ctrl_yaw = 0
        }
        
        
    }

    func sendControlData(x: Float, y: Float, z: Float, yaw: Float) {

        // Construct the flight control data object
        var controlData = DJIVirtualStickFlightControlData()
        controlData.verticalThrottle = z //throttle // in m/s

        controlData.roll = y //roll
        controlData.pitch = x //pitch
        controlData.yaw = yaw

        if self.flightController?.rollPitchControlMode == DJIVirtualStickRollPitchControlMode.angle {
            controlData.roll = x //roll
            controlData.pitch = -y //pitch
        }

        // Send the control data to the FC
        self.flightController?.send(controlData, withCompletion: { (error: Error?) in

            // There's an error so let's stop
            if error != nil {
                self.debugWindow.append("sendControlData Error")
                // Disable the timer
                self.initializeFlightMode()
                self.checkConditionAndShowWarning(withText: "SendControlError!!")
                
            }
        })
    }
}
