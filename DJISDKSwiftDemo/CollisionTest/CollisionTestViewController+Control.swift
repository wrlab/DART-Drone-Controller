//
//  CollisionTestViewController+Control.swift
//  DJISDKSwiftDemo
//
//  Created by KIST on 2023/12/20.
//  Copyright © 2023 DJI. All rights reserved.
//

import Foundation

extension CollisionTestViewController {
    
    func setupFlightMode() {
        resetTimer()
        
        self.flightModeLabel.text = "FlightMode : None"
    }
    
    func resetTimer() {
        print("invalidating")
        flightTimer?.invalidate()
        setupFlightModeWorkItem?.cancel()
    }

    func hovering() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.HOVERING
        flightModeLabel.text = "FlightMode : Hovering"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func forward() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.FORWARD
        flightModeLabel.text = "FlightMode : Forward"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func back() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.BACK
        flightModeLabel.text = "FlightMode : Back"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func right() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.RIGHT
        flightModeLabel.text = "FlightMode : Right"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func left() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.LEFT
        flightModeLabel.text = "FlightMode : Left"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func up() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.UP
        flightModeLabel.text = "FlightMode : Up"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func down() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.DOWN
        flightModeLabel.text = "FlightMode : Down"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func turn_right() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.TURN_RIGHT
        flightModeLabel.text = "FlightMode: Turn Right"

        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }
    
    func turn_left() {
        setupFlightMode()
        flightMode = FLIGHT_MODE.TURN_LEFT
        flightModeLabel.text = "FlightMode : Turn Left"
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        flightTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        
        // 1초 뒤에 타이머를 중지시키는 코드
        setupFlightModeWorkItem = DispatchWorkItem { [weak self] in
            self?.setupFlightMode() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: setupFlightModeWorkItem!)
    }

    enum FLIGHT_MODE {
        case HOVERING
        case FORWARD
        case BACK
        case RIGHT
        case LEFT
        case UP
        case DOWN
        case TURN_RIGHT
        case TURN_LEFT
    }

    @objc func timerLoop() {
        var x: Float = 0.0
        var y: Float = 0.0
        var z: Float = 0.0
        var yaw: Float = 0.0
        
        let btnSpeed: Float = 0.3
        
        // Determine the flight mode so we can set the proper values
        switch flightMode {
        case .HOVERING:
            x = 0
            y = 0
            z = 0
            yaw = 0
        case .FORWARD:
            x = 0
            y = btnSpeed
            z = 0
            yaw = 0
        case .BACK:
            x = 0
            y = -btnSpeed
            z = 0
            yaw = 0
        case .RIGHT:
            x = btnSpeed
            y = 0
            z = 0
            yaw = 0
        case .LEFT:
            x = -btnSpeed
            y = 0
            z = 0
            yaw = 0
        case .UP:
            x = 0
            y = 0
            z = btnSpeed
            yaw = 0
        case .DOWN:
            x = 0
            y = 0
            z = -btnSpeed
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
        case .none:
            break
        }

        sendControlData(x: x, y: y, z: z, yaw: yaw)
    }
    
    
    func sendControlData(x: Float, y: Float, z: Float, yaw: Float) {
//        print("Sending x: \(x), y: \(y), z: \(z), yaw: \(yaw)")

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

                print("Error sending data")

                // Disable the timer
                self.resetTimer()
            }
        })
    }
}
