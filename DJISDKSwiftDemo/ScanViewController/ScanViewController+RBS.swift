//
//  ScanViewController+RBS.swift
//  DJISDKSwiftDemo
//
//  Created by kist on 2023/07/19.
//  Copyright © 2023 DJI. All rights reserved.
//

import UIKit
import AVFoundation
import ARKit
import RBSManager

extension ScanViewController: RBSManagerDelegate {
    
    func setupRBS() {
        droneManager = RBSManager.sharedManager()
        droneManager?.delegate = self

        // Load IP Address
        loadSettings()

        // add toolbar buttons
        updateTitleStates(false)
        navigationItem.rightBarButtonItems?.append(UIBarButtonItem(barButtonSystemItem: .bookmarks, target: self, action: #selector(onHostButton)))

        // update ROS State
        updateROSState()

        // Subscribe goal point
        testSubscriber = droneManager?.addSubscriber(topic: "/planner/command/trajectory", messageClass: MultiDOFJointTrajectoryMessage.self, response: { (message) -> (Void) in

            // store the message for other operations
            let Message = message as? MultiDOFJointTrajectoryMessage

            // update the view with message data
            self.updateWithGoalMessage(Message!)
        })
        testSubscriber?.messageType = "trajectory_msgs/MultiDOFJointTrajectory"
    }

    func updateROSState() {
        UIView.transition(with: self.ROSStateLabel, duration: 0.5, options: .transitionCrossDissolve, animations: {
            if self.droneManager?.connected == true {
                self.ROSStateLabel.text = "ROS Connected"
                self.ROSStateLabel.backgroundColor = UIColor.green
            } else {
                self.ROSStateLabel.text = "ROS Not Connected"
                self.ROSStateLabel.backgroundColor = UIColor.red
            }
        })
    }

    @objc func onHostButton() {
        initializeFlightMode()
        
        // change the host used by the websocket
        let ac = UIAlertController(title: "Enter socket host", message: "IP or name of ROS master\nWRL : 192.168.1.59:9090", preferredStyle: UIAlertController.Style.alert)

        ac.addTextField { (textField : UITextField) -> Void in
            textField.placeholder = "Host"
            textField.text = self.ROSSocketHost
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { (result : UIAlertAction) -> Void in
        }
        let okAction = UIAlertAction(title: "OK", style: .default) { (result : UIAlertAction) -> Void in
            if let textField = ac.textFields?.first {
                self.ROSSocketHost = textField.text
                self.saveSettings()
            }
            self.onConnectROSButton()
        }

        ac.addAction(cancelAction)
        ac.addAction(okAction)
        self.present(ac, animated: true, completion: nil)
    }

    func updateTitleStates(_ connected: Bool) {

        if connected {
            ROSConnectionTitle = "Disconnect ROS"
        } else {
            ROSConnectionTitle = "Connect ROS"
        }
    }

    private func onConnectROSButton() {
        if droneManager?.connected == true {
            droneManager?.disconnect()
        } else {
            if ROSSocketHost != nil {
                // the manager will produce a delegate error if the socket host is invalid
                droneManager?.connect(address: ROSSocketHost!)
            } else {
                // print log error
                print("Missing socket host value --> use host button")
            }
        }
    }

    func loadSettings() {
        let defaults = UserDefaults.standard
        ROSSocketHost = defaults.string(forKey: "ros_socket_host")
    }

    func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(ROSSocketHost, forKey: "ros_socket_host")
    }
    
    func updateWithGoalMessage(_ message: MultiDOFJointTrajectoryMessage) {
        // ROS 알고리즘과 DJI의 yaw각 부호가 반대임 (gyaw = -message.yaw)
        // ROS 알고리즘은 카메라의 방향이 x축의 방향을 바라보고 있음 (DJI는 y축의 방향을 바라보고 있음)
        
        let translation = message.points?.last?.transforms?[0].translation
        let rotation_quat = message.points?.last?.transforms?[0].rotation
        let rotation_euler = quatToEulerAngles(rotation_quat)
        
        gx = Float(translation!.x)
        gy = Float(translation!.y)
        gz = Float(translation!.z)
        gyaw = normalizeAngle(-rotation_euler!.2 + 90.0)
        
        startYaw = cyaw
    }

    func quatToEulerAngles(_ quaternion: QuaternionMessage?) -> (Float, Float, Float)? {
        
        let qx = Float(quaternion!.x)
        let qy = Float(quaternion!.y)
        let qz = Float(quaternion!.z)
        let qw = Float(quaternion!.w)
        
        let t1 = 2 * (qw * qx + qy * qz)
        let t2 = 1 - 2 * (qx * qx + qy * qy)
        let t3 = sqrt(1 + 2 * (qw * qy - qx * qz))
        let t4 = sqrt(1 - 2 * (qw * qy - qx * qz))
        let t5 = 2 * (qw * qz + qx * qy)
        let t6 = 1 - 2 * (qy * qy + qz * qz)
        
        let roll = atan2(t1, t2) / .pi * 180.0
        let pitch = (-.pi/2 + 2 * atan2(t3, t4)) / .pi * 180.0
        let yaw = atan2(t5, t6) / .pi * 180.0
        return (roll, pitch, yaw)
    }
    
    
    
    
    
    
    func managerDidConnect(_ manager: RBSManager) {
        updateTitleStates(true)
        updateROSState()
    }

    func manager(_ manager: RBSManager, threwError error: Error) {
        if (manager.connected == false) {
            updateTitleStates(false)
        }
        print(error.localizedDescription)
    }

    func manager(_ manager: RBSManager, didDisconnect error: Error?) {
        updateTitleStates(false)
        updateROSState()
        
        self.debugWindow.append(error?.localizedDescription ?? "connection did disconnect")
    }
    
    
}
