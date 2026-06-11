//  VirtualSticksViewController.swift
//  Created by Dennis Baldwin on 3/18/20.
//  Copyright © 2020 DroneBlocks, LLC. All rights reserved.
//
//  Make sure you know what you're doing before running this code. This code makes use of the Virtual Sticks API.
//  This code has only been tested on DJI Spark, but should work on other DJI platforms. I recommend doing this outdoors to get familiar with the
//  functionality. It can certainly be run indoors since Virtual Sticks do not make use of GPS. Please make sure your flight mode switch is in
//  the default position. If any point you need to take control the switch can be toggled out of the default position so you have manual control
//  again. Virtual Sticks DOES NOT allow you to add any manual input to the flight controller when this mode is enabled. Good luck and I hope
//  to experiment with other flight paths soon.
import UIKit
import DJISDK
import CDJoystick
import Network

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
    case GO
}

class VirtualSticksViewController: UIViewController {
    
    // UDP connection
    var didReceiveDataHandler: ((Data) -> ())? = nil
    
    var connection: NWConnection?
    var hostUDP: NWEndpoint.Host = "172.16.0.99"
    // Ser 127.0.0.1
    // PNJ 192.168.1.162
    // Yoo 192.168.1.52
    // MAC 192.168.1.167
    // LVL 172.16.0.99 or 98
    var portUDP: NWEndpoint.Port = 8888
    var msg = "Please Check UDP connection . . ."
    // end
    
    // 조이스틱
    @IBOutlet weak var leftJoystick: CDJoystick!
    @IBOutlet weak var rightJoystick: CDJoystick!
    
    // present = 현재 값
    @IBOutlet weak var present_x: UILabel!
    @IBOutlet weak var present_y: UILabel!
    @IBOutlet weak var present_z: UILabel!
    @IBOutlet weak var present_yaw: UILabel!
    
    // goal = 목표 값
    @IBOutlet weak var goal_x: UITextField!
    @IBOutlet weak var goal_y: UITextField!
    @IBOutlet weak var goal_z: UITextField!
    @IBOutlet weak var goal_yaw: UITextField!
    
    // dis = 목표와 현재의 차이 값
    @IBOutlet weak var dis_x: UILabel!
    @IBOutlet weak var dis_y: UILabel!
    @IBOutlet weak var dis_z: UILabel!
    @IBOutlet weak var dis_yaw: UILabel!
    
    // DJISDK API, Timer 설정
    var flightController: DJIFlightController?
    var flightMode: FLIGHT_MODE?
    var count = 0           // Timer count
    var travel_count = 0    // travel 현재 번호
    weak var timer: Timer?
    weak var timer2: Timer?
    weak var main_timer: Timer?
    weak var vision_timer: Timer?
    weak var travel_timer: Timer?
    weak var show_timer: Timer?
    
    // Send Control Data에 이용
    var radians: Float = 0.0
    let velocity: Float = 0.1
    var x: Float = 0.0
    var y: Float = 0.0
    var z: Float = 0.0
    var yaw: Float = 0.0
    var yawSpeed: Float = 30.0
    var throttle: Float = 0.0
    var roll: Float = 0.0
    var pitch: Float = 0.0
    
    // Control Data 계산에 이용
    var px: Float = 0.0
    var py: Float = 0.0
    var pz: Float = 0.0
    var pyaw: Float = 0.0
    var gx: Float = 0.0
    var gy: Float = 0.0
    var gz: Float = 0.0
    var gyaw: Float = 0.0
    var dx: Float = 0.0
    var dy: Float = 0.0
    var dz: Float = 0.0
    var dyaw: Float = 0.0
    var gx_send: Float = 0.0
    var gy_send: Float = 0.0
    var gz_send: Float = 0.0
    var gyaw_send: Float = 0.0
    
    // waypoint 좌표 값
    @IBOutlet weak var x0: UITextField!
    @IBOutlet weak var y0: UITextField!
    @IBOutlet weak var z0: UITextField!
    @IBOutlet weak var yaw0: UITextField!
    @IBOutlet weak var x1: UITextField!
    @IBOutlet weak var y1: UITextField!
    @IBOutlet weak var z1: UITextField!
    @IBOutlet weak var yaw1: UITextField!
    @IBOutlet weak var x2: UITextField!
    @IBOutlet weak var y2: UITextField!
    @IBOutlet weak var z2: UITextField!
    @IBOutlet weak var yaw2: UITextField!
    @IBOutlet weak var x3: UITextField!
    @IBOutlet weak var y3: UITextField!
    @IBOutlet weak var z3: UITextField!
    @IBOutlet weak var yaw3: UITextField!
    @IBOutlet weak var x4: UITextField!
    @IBOutlet weak var y4: UITextField!
    @IBOutlet weak var z4: UITextField!
    @IBOutlet weak var yaw4: UITextField!
    @IBOutlet weak var x5: UITextField!
    @IBOutlet weak var y5: UITextField!
    @IBOutlet weak var z5: UITextField!
    @IBOutlet weak var yaw5: UITextField!
    @IBOutlet weak var x6: UITextField!
    @IBOutlet weak var y6: UITextField!
    @IBOutlet weak var z6: UITextField!
    @IBOutlet weak var yaw6: UITextField!
    @IBOutlet weak var x7: UITextField!
    @IBOutlet weak var y7: UITextField!
    @IBOutlet weak var z7: UITextField!
    @IBOutlet weak var yaw7: UITextField!
    @IBOutlet weak var x8: UITextField!
    @IBOutlet weak var y8: UITextField!
    @IBOutlet weak var z8: UITextField!
    @IBOutlet weak var yaw8: UITextField!
    @IBOutlet weak var x9: UITextField!
    @IBOutlet weak var y9: UITextField!
    @IBOutlet weak var z9: UITextField!
    @IBOutlet weak var yaw9: UITextField!
    
    var xList = [String?](repeating: "0.0", count: 24)
    var yList = [String?](repeating: "0.0", count: 24)
    var zList = [String?](repeating: "0.0", count: 24)
    var yawList = [String?](repeating: "0.0", count: 24)
    
    @IBOutlet weak var travel_point_label: UILabel!
    var limit: Int = 0
    
    // UI Image View
    @IBOutlet weak var Playground: UIView!
    @IBOutlet weak var Drone: UIImageView!
    @IBOutlet weak var Waypoint: UIImageView!
    @IBOutlet weak var travel_point: UIImageView!
    @IBOutlet weak var throttle_A: UILabel!
    @IBOutlet weak var yaw_A: UILabel!
    
    @IBOutlet weak var check: UILabel!
    // Area Optitrack Limitation (m)
    let control_Xmax: Float = 1.6
    let control_Xmin: Float = -1.4
    let control_Ymax: Float = 1.45
    let control_Ymin: Float = -1.55
    
    // Waypoint Area Distance from Control Area
    let safe_dis: Float = 0.5
    
    // PID-control best
    //    let Kp_x: Float = 0.4
    //    let Kp_y: Float = 0.4
    //    let Ki_x: Float = 0.05
    //    let Ki_y: Float = 0.05
    //    let Kd_x: Float = 1.5
    //    let Kd_y: Float = 1.5
    var K_p: Float = 0.4
    var K_i: Float = 0.05
    var K_d: Float = 1.5
    var maxIgain: Float = 0.08
    
    var dx_pre: Float = 0
    var dy_pre: Float = 0
    var vx_pre: Float = 0
    var vy_pre: Float = 0
    let dt: Float = 0.05
    
    @IBOutlet weak var PX: UILabel!
    @IBOutlet weak var PY: UILabel!
    @IBOutlet weak var IX: UILabel!
    @IBOutlet weak var IY: UILabel!
    @IBOutlet weak var DX: UILabel!
    @IBOutlet weak var DY: UILabel!
    @IBOutlet weak var finalX: UILabel!
    @IBOutlet weak var finalY: UILabel!
    
    var P_x: Float = 0.0
    var P_y: Float = 0.0
    var I_x: Float = 0.0
    var I_y: Float = 0.0
    var D_x: Float = 0.0
    var D_y: Float = 0.0
    
    @IBOutlet weak var Kp: UITextField!
    @IBOutlet weak var Ki: UITextField!
    @IBOutlet weak var Kd: UITextField!
    @IBOutlet weak var Igain_max: UITextField!
    
    // Vision Positioning
    @IBOutlet weak var Vision: UILabel!
    var go_start: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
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
                
                // Set control modes
                self.flightController?.yawControlMode = DJIVirtualStickYawControlMode.angularVelocity
                
                self.flightController?.isVirtualStickAdvancedModeEnabled = true
                
                DJIFlightAssistant().setVisualObstaclesAvoidanceDistance(1.0, on: .horizontal) // NOJIN EDIT
            }
            
            show_timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(update), userInfo: nil, repeats: true)
        }
        
        goal_x.text = "-0.2"
        goal_y.text = "-0.4"
        goal_z.text = "1.2"
        goal_yaw.text = "0.0"
        
        x0.text = "0.75"; y0.text = "-0.8"; z0.text = "1.2"; yaw0.text = "90"
        x1.text = "0.75"; y1.text = "0.68"; z1.text = "1.2"; yaw1.text = "90"
        x2.text = "0.75"; y2.text = "0.68"; z2.text = "1.2"; yaw2.text = "0"
        x3.text = "-0.57"; y3.text = "0.68"; z3.text = "1.2"; yaw3.text = "0"
        x4.text = "-0.57"; y4.text = "0.68"; z4.text = "1.2"; yaw4.text = "-90"
        x5.text = "-0.57"; y5.text = "-0.8"; z5.text = "1.2"; yaw5.text = "-90"
        x6.text = "-0.57"; y6.text = "-0.8"; z6.text = "1.2"; yaw6.text = "-180"
        x7.text = "0.75"; y7.text = "-0.8"; z7.text = "1.2"; yaw7.text = "-180"
        x8.text = "-0.2"; y8.text = "-0.8"; z8.text = "1.2"; yaw8.text = "90"
        x9.text = "-0.2"; y9.text = "-0.8"; z9.text = "1.2"; yaw9.text = "90"
        
        
        // Setup joysticks
        // Throttle/yaw
        leftJoystick.trackingHandler = { [self] joystickData in
            self.yaw = Float(joystickData.velocity.x) * self.yawSpeed
            
            self.throttle = Float(joystickData.velocity.y) * 5.0 * -1.0 // inverting joystick for throttle
            
            self.sendControlData(x: self.pitch, y: self.roll, z: self.throttle)
            
        }
        
        // Pitch/roll
        rightJoystick.trackingHandler = { joystickData in
            
            self.pitch = Float(joystickData.velocity.x) * 2.0
            self.roll = Float(joystickData.velocity.y) * 2.0 * -1.0
            
            
            self.sendControlData(x: self.pitch, y: self.roll, z: self.throttle)
            
        }
    }
    
    // User clicks the enter virtual sticks button
    @IBAction func enableVirtualSticks(_ sender: Any) {
        toggleVirtualSticks(enabled: true)
    }
    
    // User clicks the exit virtual sticks button
    @IBAction func disableVirtualSticks(_ sender: Any) {
        toggleVirtualSticks(enabled: false)
    }
    
    // Handles enabling/disabling the virtual sticks
    private func toggleVirtualSticks(enabled: Bool) {
        
        // Let's set the VS mode
        self.flightController?.setVirtualStickModeEnabled(enabled, withCompletion: { (error: Error?) in
            
            // If there's an error let's stop
            guard error == nil else { return }
            
            print("Are virtual sticks enabled? \(enabled)")
            
        })
        
    }
    
    @IBAction func takeoff(_ sender: UIButton) {
        DJISDKManager.missionControl()?.scheduleElement(DJITakeOffAction())
        DJISDKManager.missionControl()?.startTimeline()
        DJISDKManager.missionControl()?.unscheduleEverything()
    }
    
    @IBAction func land(_ sender: UIButton) {
        DJISDKManager.missionControl()?.scheduleElement(DJILandAction())
        DJISDKManager.missionControl()?.startTimeline()
        DJISDKManager.missionControl()?.unscheduleEverything()
    }
    
    @IBAction func hovering(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.HOVERING
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func forward(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.FORWARD
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func back(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.BACK
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func right(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.RIGHT
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func left(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.LEFT
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
        
    }
    
    @IBAction func up(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.UP
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func down(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.DOWN
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        // Note: changing the frequency will have an impact on the distance flown so BE CAREFUL
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func turn_right(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.TURN_RIGHT
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    @IBAction func turn_left(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.TURN_LEFT
        
        // Schedule the timer at 20Hz while the default specified for DJI is between 5 and 25Hz
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
        timer2 = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(stop), userInfo: nil, repeats: true)
    }
    
    // UDP connection
    @IBAction func connect(_ sender: UIButton) { //binding UDP
        connectToUDP(hostUDP, portUDP)
        
        sender.tintColor = UIColor.red
    }
    
    @IBAction func get(_ sender: UIButton) {
        main_timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(get_coor), userInfo: nil, repeats: true)
        
        sender.tintColor = UIColor.red
    }
    
    @IBAction func go(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.GO
        go_start = true
        K_p = (Kp.text! as NSString).floatValue
        K_i = (Ki.text! as NSString).floatValue
        K_d = (Kd.text! as NSString).floatValue
        maxIgain = (Igain_max.text! as NSString).floatValue
        I_x = 0
        I_y = 0
        dx_pre = 0
        dy_pre = 0
        vx_pre = 0
        vy_pre = 0
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
    }
    
    @IBAction func emergency_home(_ sender: UIButton) {
        setupFlightMode()
        flightMode = FLIGHT_MODE.GO
        go_start = true
        goal_x.text = "-0.2"
        goal_y.text = "-0.4"
        goal_z.text = "1.2"
        goal_yaw.text = "0.0"
        I_x = 0
        I_y = 0
        dx_pre = 0
        dy_pre = 0
        vx_pre = 0
        vy_pre = 0
        Kp.text = "0.8"
        Ki.text = "0.05"
        Kd.text = "0.8"
        Igain_max.text = "0.8"
        K_p = (Kp.text! as NSString).floatValue
        K_i = (Ki.text! as NSString).floatValue
        K_d = (Kd.text! as NSString).floatValue
        maxIgain = (Igain_max.text! as NSString).floatValue
        
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
    }
    
    @IBAction func set_vision(_ sender: UIButton) {
        vision_timer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: #selector(vision), userInfo: nil, repeats: true)
        
        sender.tintColor = UIColor.red
    }
    
    // Vision position func
    @objc func vision() {
        self.flightController?.setVisionAssistedPositioningEnabled(false , withCompletion: { (error: Error?) in
            
            if error != nil {
                self.Vision.text = "Error"
            } else {
                self.Vision.text = "Good"
            }
        })
    }
    
    // travel point, label, UIimage update
    @objc func update() {
        travel_point_label.text = "Waypoint : \(travel_count+1)/\(limit+1)"
        
        // PID Control Value show
        PX.text = "\(round(P_x*1000)/1000)"
        PY.text = "\(round(P_y*1000)/1000)"
        IX.text = "\(round(I_x*1000)/1000)"
        IY.text = "\(round(I_y*1000)/1000)"
        DX.text = "\(round(D_x*1000)/1000)"
        DY.text = "\(round(D_y*1000)/1000)"
        
        // Drone UIimage show
        let temp1 = (px - control_Xmin)/(control_Xmax - control_Xmin)
        let temp2 = 1 - (py - control_Ymin)/(control_Xmax - control_Xmin)
        Drone.frame.origin.x = CGFloat(temp1) * Playground.frame.width - Drone.frame.width/2
        Drone.frame.origin.y = CGFloat(temp2) * Playground.frame.height - Drone.frame.height/2
        
        // Waypoint UIimage show
        let temp3 = (gx - control_Xmin)/(control_Xmax - control_Xmin)
        let temp4 = 1 - (gy - control_Ymin)/(control_Ymax - control_Ymin)
        Waypoint.frame.origin.x = CGFloat(temp3) * Playground.frame.width - Waypoint.frame.width/2
        Waypoint.frame.origin.y = CGFloat(temp4) * Playground.frame.height - Waypoint.frame.height/2
        
        // Travelpoint UIimage show
        if travel_count == 0 {
            let temp5 = ((x0.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y0.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 1 {
            let temp5 = ((x1.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y1.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 2 {
            let temp5 = ((x2.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y2.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 3 {
            let temp5 = ((x3.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y3.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 4 {
            let temp5 = ((x4.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y4.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 5 {
            let temp5 = ((x5.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y5.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 6 {
            let temp5 = ((x6.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y6.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 7 {
            let temp5 = ((x7.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y7.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 8 {
            let temp5 = ((x8.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y8.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        } else if travel_count == 9 {
            let temp5 = ((x9.text! as NSString).floatValue - control_Xmin)/(control_Xmax - control_Xmin)
            let temp6 = 1 - ((y9.text! as NSString).floatValue - control_Ymin)/(control_Ymax - control_Ymin)
            
            travel_point.frame.origin.x = CGFloat(temp5) * Playground.frame.width - travel_point.frame.width/2
            travel_point.frame.origin.y = CGFloat(temp6) * Playground.frame.height - travel_point.frame.height
            
        }
    }
    
    // stop timer func
    @objc func stop() {
        
        if count > 5 {
            self.count = 0
            self.timer?.invalidate()
            self.timer2?.invalidate()
        }
        
        else {
            count = count + 1
        }
        
    }
    
    // Called before any new flight mode is initiated
    func setupFlightMode() {
        
        // Reset radians
        radians = 0.0
        count = 0
        travel_count = 0
        // Invalidate timer if necessary
        // This allows switching between flight modes
        if timer != nil {
            print("invalidating")
            timer?.invalidate()
            timer2?.invalidate()
            travel_timer?.invalidate()
        }
    }
    
    // UI를 Touch할때 func
    override func touchesBegan(_ touches: Set<UITouch> , with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        
        let touch = touches.first!
        if touch.view == Playground {
            var location = touch.location(in: Playground)
            
            if location.x < CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width {
                location.x = CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width
            } else if location.x > Playground.frame.width - CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width {
                location.x = Playground.frame.width - CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width
            }
            
            if location.y < CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height {
                location.y = CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height
            } else if location.y > Playground.frame.height - CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height {
                location.y = Playground.frame.height - CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height
            }
            goal_x.text = "\(round((Float(location.x / Playground.frame.width) * (control_Xmax - control_Xmin) + control_Xmin)*1000)/1000)"
            goal_y.text = "\(round((Float((Playground.frame.height - location.y) / Playground.frame.height) * (control_Ymax - control_Ymin) + control_Ymin)*1000)/1000)"
            return
        }
    }
    
    // UI를 Move할때 func
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        
        let touch = touches.first!
        if touch.view == Playground {
            var location = touch.location(in: Playground)
            
            if location.x < CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width {
                location.x = CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width
            } else if location.x > Playground.frame.width - CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width {
                location.x = Playground.frame.width - CGFloat(safe_dis/(control_Xmax - control_Xmin)) * Playground.frame.width
            }
            
            if location.y < CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height {
                location.y = CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height
            } else if location.y > Playground.frame.height - CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height {
                location.y = Playground.frame.height - CGFloat(safe_dis/(control_Ymax - control_Ymin)) * Playground.frame.height
            }
            
            goal_x.text = "\(round((Float(location.x / Playground.frame.width) * (control_Xmax - control_Xmin) + control_Xmin)*1000)/1000)"
            goal_y.text = "\(round((Float((Playground.frame.height - location.y) / Playground.frame.height) * (control_Ymax - control_Ymin) + control_Ymin)*1000)/1000)"
            return
        }
    }
}



