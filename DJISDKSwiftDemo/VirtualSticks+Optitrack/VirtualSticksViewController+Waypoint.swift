//
//  VirtualSticksViewController+Waypoint.swift
//  DJISDKSwiftDemo
//
//  Created by WRL on 2022/12/12.
//  Copyright © 2022 DJI. All rights reserved.
//

import Foundation

extension VirtualSticksViewController{
    
    @IBAction func travel_scanWaypoints(_ sender: UIButton) {
        xList = [ "0.0", "-0.05", "0.05", "0.65", "0.65", "0.65","-0.30","-0.30","-0.30","-0.30","0.65", "0.65",
                  "0.65", "0.65", "0.65","-0.30","-0.30","-0.30","-0.30","0.65", "0.65",
                  "0.65", "0.65", "0.65","-0.30","-0.30","-0.30","-0.30","0.65", "0.65", "0.0"]
        yList = [ "-0.05", "0.05", "0.05", "-0.7" , "0.38", "0.38", "0.38", "0.38", "-0.7","-0.7" ,"-0.7","-0.7" ,
                 "-0.7" , "0.38", "0.38", "0.38", "0.38", "-0.7","-0.7" ,"-0.7","-0.7" ,
                 "-0.7" , "0.38", "0.38", "0.38", "0.38", "-0.7","-0.7" ,"-0.7","-0.7" , "0.0"]
        zList = ["0.3", "0.3", "0.3", "0.8" , "0.8" , "0.8" , "0.8" , "0.8" , "0.8" , "0.8" , "0.8", "0.8" ,
                  "1.3" , "1.3" , "1.3" , "1.3" , "1.3" , "1.3" , "1.3" , "1.3", "1.3" ,
                  "1.8" , "1.8" , "1.8" , "1.8" , "1.8" , "1.8" , "1.8" , "1.8", "1.8" , "0.5"]
        yawList = [ "0", "120", "-120", "90"  ,  "90" ,  "0"  ,  "0"  , "-90" , "-90" ,"-180" ,"-180", "90"  ,
                  "90"  ,  "90" ,  "0"  ,  "0"  , "-90" , "-90" ,"-180" ,"-180", "90"  ,
                  "90"  ,  "90" ,  "0"  ,  "0"  , "-90" , "-90" ,"-180" ,"-180", "90"  , "0" ]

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

        limit = xList.count-1

        travel_timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(travel_counter), userInfo: nil, repeats: true)
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
    }
    
    @IBAction func travel_manualWaypoints(_ sender: UIButton) { //waypoint travel
        xList = [x0.text, x1.text, x2.text, x3.text, x4.text, x5.text, x6.text, x7.text, x8.text, x9.text]
        yList = [y0.text, y1.text, y2.text, y3.text, y4.text, y5.text, y6.text, y7.text, y8.text, y9.text]
        zList = [z0.text, z1.text, z2.text, z3.text, z4.text, z5.text, z6.text, z7.text, z8.text, z9.text]
        yawList = [yaw0.text, yaw1.text, yaw2.text, yaw3.text, yaw4.text, yaw5.text, yaw6.text, yaw7.text, yaw8.text, yaw9.text]
        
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
        
        travel_timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(travel_counter), userInfo: nil, repeats: true)
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(timerLoop), userInfo: nil, repeats: true)
    }
    
    // travel point counter func
    @objc func travel_counter() {
        
        if count > 10 {
            self.count = 0
            travel_count += 1 //start from 0
            
            if travel_count > limit { //continue to index=limit
                self.travel_count = 0
                
                self.timer?.invalidate()
                self.timer2?.invalidate()
                self.travel_timer?.invalidate()
            }
        }
        
        else {
            count = count + 1
        }
        
        goal_x.text = xList[travel_count]
        goal_y.text = yList[travel_count]
        goal_z.text = zList[travel_count]
        goal_yaw.text = yawList[travel_count]
    }
    
    @IBAction func travel_stepper(_ sender: UIStepper) {
        travel_count = Int(sender.value)
        if travel_count > limit {
            travel_count %= (limit + 1)
        }
    }
    
    @IBAction func limit_stepper(_ sender: UIStepper) {
        limit = Int(sender.value)
        if limit > 9 {
            limit %= 10
        }
    }
    
    @IBAction func slider_th(_ sender: UISlider) {
        throttle_A.text = "\(round(sender.value)/10)"
        goal_z.text = throttle_A.text
    }
    
    @IBAction func slider_yaw(_ sender: UISlider) {
        yaw_A.text = "\(Int(round(sender.value)) / 5 * 5)"
        goal_yaw.text = yaw_A.text
    }
    
    @IBAction func set_waypoint(_ sender: UIButton) {
        if travel_count == 0 {
            x0.text = goal_x.text
            y0.text = goal_y.text
            z0.text = goal_z.text
            yaw0.text = goal_yaw.text
        } else if travel_count == 1 {
            x1.text = goal_x.text
            y1.text = goal_y.text
            z1.text = goal_z.text
            yaw1.text = goal_yaw.text
        } else if travel_count == 2 {
            x2.text = goal_x.text
            y2.text = goal_y.text
            z2.text = goal_z.text
            yaw2.text = goal_yaw.text
        } else if travel_count == 3 {
            x3.text = goal_x.text
            y3.text = goal_y.text
            z3.text = goal_z.text
            yaw3.text = goal_yaw.text
        } else if travel_count == 4 {
            x4.text = goal_x.text
            y4.text = goal_y.text
            z4.text = goal_z.text
            yaw4.text = goal_yaw.text
        } else if travel_count == 5 {
            x5.text = goal_x.text
            y5.text = goal_y.text
            z5.text = goal_z.text
            yaw5.text = goal_yaw.text
        } else if travel_count == 6 {
            x6.text = goal_x.text
            y6.text = goal_y.text
            z6.text = goal_z.text
            yaw6.text = goal_yaw.text
        } else if travel_count == 7 {
            x7.text = goal_x.text
            y7.text = goal_y.text
            z7.text = goal_z.text
            yaw7.text = goal_yaw.text
        } else if travel_count == 8 {
            x8.text = goal_x.text
            y8.text = goal_y.text
            z8.text = goal_z.text
            yaw8.text = goal_yaw.text
        }  else if travel_count == 9 {
            x9.text = goal_x.text
            y9.text = goal_y.text
            z9.text = goal_z.text
            yaw9.text = goal_yaw.text
        }
    }
}
