//
//  VirtualSticksViewController+Getcoord.swift
//  DJISDKSwiftDemo
//
//  Created by WRL on 2022/12/12.
//  Copyright © 2022 DJI. All rights reserved.
//

import Foundation

extension VirtualSticksViewController{
    // Get coordinate from Optitrack
    @objc func get_coor() {
        let str = ""
        
//        if(go_start){
//            str = "\(gx_send),\(gy_send),\(gz_send),\(gyaw_send),\(K_p),\(K_i),\(K_d),\(maxIgain)"
//        } else{
//            str = "\(gx_send),\(gy_send),\(gz_send),\(gyaw_send)"
//        }
//        go_start = false

        
        sendUDP(str)
        receiveUDP()
        
        let coor = msg.components(separatedBy: " ")
        self.present_x.text = coor[0]
        self.present_y.text = coor[2] //foward back
        self.present_z.text = coor[1] //altitude
        self.present_yaw.text = coor[3]
        
        px = (coor[0] as NSString).floatValue   //current right left
        py = (coor[2] as NSString).floatValue   //current foward back
        pz = (coor[1] as NSString).floatValue   //current altitude
        pyaw = (coor[3] as NSString).floatValue //current yaw
        
        if (px > control_Xmin && px < control_Xmax && py > control_Ymin && py < control_Ymax) {
        } else {
            goal_x.text = "-0.2"
            goal_y.text = "-0.4"
            goal_z.text = "1.2"
            goal_yaw.text = "0.0"
        }
        
        gx = (goal_x.text! as NSString).floatValue //right
        gy = (goal_y.text! as NSString).floatValue //foward
        gz = (goal_z.text! as NSString).floatValue //altitude
        gyaw = (goal_yaw.text! as NSString).floatValue
        
        let dx1 = (gx - px) * Float(__cospi(Double(pyaw)/180.0))
        let dx2 = (gx - px) * Float(__sinpi(Double(pyaw)/180.0))
        let dy1 = (gy - py) * Float(__cospi(Double(pyaw)/180.0))
        let dy2 = (gy - py) * Float(__sinpi(Double(pyaw)/180.0))
        
        dx = Float(dx1 - dy2) //right left controll with roll +sign right
        dy = Float(dy1 + dx2) //foward back controll with pitch +sign foward
        
        dz = gz - pz
        let dyaw_ = gyaw - pyaw

        if(dyaw_ < -180) {
            dyaw = 360 + dyaw_
        } else if (dyaw_ > 180){
            dyaw = dyaw_ - 360
        } else {
            dyaw = dyaw_
        }
        
        dis_x.text = String(dx)
        dis_y.text = String(dy)
        dis_z.text = String(dz)
        dis_yaw.text = String(dyaw)
    }
}
