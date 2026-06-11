//
//  File.swift
//  DJISDKSwiftDemo
//
//  Created by KIST on 2023/09/01.
//  Copyright © 2023 DJI. All rights reserved.
//

import UIKit
import Foundation
import CocoaAsyncSocket

extension ScanViewController: GCDAsyncUdpSocketDelegate {
    
    func setupCocoa() {
        socket = GCDAsyncUdpSocket(delegate: self, delegateQueue: .main)
        iPadPort = 9000
        
        // Load iPhone IP Address
        loadUDPSettings()
        
        UDPConnectionButton = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(setupUDPConnection))
        remoteButton = UIBarButtonItem(barButtonSystemItem: .camera, target: self, action: #selector(remoteControliPhone))
        
        navigationItem.rightBarButtonItems?.append(UDPConnectionButton)
        navigationItem.rightBarButtonItems?.append(remoteButton)
        
        remoteButton.isEnabled = false
    }
    
    func udpSocket(_ sock: GCDAsyncUdpSocket, didReceive data: Data, fromAddress address: Data, withFilterContext filterContext: Any?) {
        
        if data.count == MemoryLayout<Float>.size * 4 {
            var x: Float = 0.0
            var y: Float = 0.0
            var z: Float = 0.0
            var yaw: Float = 0.0
            
            _ = withUnsafeMutableBytes(of: &x) { data.copyBytes(to: $0) }
            _ = withUnsafeMutableBytes(of: &y) { data.dropFirst(MemoryLayout<Float>.size).copyBytes(to: $0) }
            _ = withUnsafeMutableBytes(of: &z) { data.dropFirst(2 * MemoryLayout<Float>.size).copyBytes(to: $0) }
            _ = withUnsafeMutableBytes(of: &yaw) { data.dropFirst(3 * MemoryLayout<Float>.size).copyBytes(to: $0) }
            
            // ARKit의 yaw각의 방향이 DJI와 반대임 -> cyaw = -yaw
            cx = x
            cy = y
            cz = z
            cyaw = -yaw
            
            placeInMap(icon: droneIcon, x: cx, y: cy, yaw: cyaw)
        } else if let message = String(data: data, encoding: .utf8) {
            debugWindow.append("iOS : \(message)\n")
            if message == "Ready to receive pose?" {
                sendToClient(message: "Ready to receive pose")
            }
        } else {
            debugWindow.append("Cocoa : Received data is not of expected size")
        }
        
    }
    
    func sendToClient(message: String) {
        if let data = message.data(using: .utf8) {
            socket.send(data, withTimeout: -1, tag: 0)
            self.debugWindow.append("send message to iOS : \(message)")
        }
    }
    
    @objc func setupUDPConnection() {
        initializeFlightMode()
        
        // change the host used by the websocket
        let ac = UIAlertController(title: "Enter UDP Cocoa Socket",
                                   message: "iPhone IP\n" +
                                            "ML2 : 10.0.0.10\n" +
                                            "i15 : 192.168.1.126",
                                   preferredStyle: UIAlertController.Style.alert)

        ac.addTextField { (textField : UITextField) -> Void in
            textField.placeholder = "iPhone IP"
            textField.text = self.iPhoneSocketHost
        }
        
        ac.addTextField { (textField : UITextField) -> Void in
            textField.placeholder = "iPhone Port"
            textField.text = "\(self.iPhonePort ?? 0000)"
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { (result : UIAlertAction) -> Void in
        }
        let okAction = UIAlertAction(title: "OK", style: .default) { (result : UIAlertAction) -> Void in
            if let hostField = ac.textFields?[0],
               let portField = ac.textFields?[1],
               let host = hostField.text,
               let port = UInt16(portField.text ?? "") {
                self.iPhoneSocketHost = host
                self.iPhonePort = port
                self.saveUDPSettings()
                
            } else {
                self.setupUDPConnection()
            }
            
            self.onConnectUDPButton()
        }

        ac.addAction(cancelAction)
        ac.addAction(okAction)
        self.present(ac, animated: true, completion: nil)
    }
    
    private func onConnectUDPButton() {
        UIView.transition(with: self.UDPStateLabel, duration: 0.5, options: .transitionCrossDissolve, animations: {
            do {
                print(self.iPhoneSocketHost, self.iPhonePort)
                try self.socket.bind(toPort: self.iPadPort)
                try self.socket.connect(toHost: self.iPhoneSocketHost, onPort: self.iPhonePort)
                try self.socket.beginReceiving()
                
                print("Cocoa UDP socket 연결 성공")
                self.UDPStateLabel.text = "UDP binded"
                self.UDPStateLabel.backgroundColor = UIColor.green
                
                self.UDPConnectionButton.isEnabled = false
                self.remoteButton.isEnabled = true
            } catch let error {
                print("Cocoa UDP socket 연결 실패:", error.localizedDescription)
                self.UDPStateLabel.text = "UDP not binded"
                self.UDPStateLabel.backgroundColor = UIColor.red
                
                self.UDPConnectionButton.isEnabled = true
                self.remoteButton.isEnabled = false
            }
        })
    }
    
    func loadUDPSettings() {
        let defaults = UserDefaults.standard
        iPhoneSocketHost = defaults.string(forKey: "iphone_socket_host")
        iPhonePort = UInt16(defaults.integer(forKey: "iphone_port"))
    }
    
    func saveUDPSettings() {
        let defaults = UserDefaults.standard
        defaults.set(iPhoneSocketHost, forKey: "iphone_socket_host")
        defaults.set(Int(iPhonePort), forKey: "iphone_port")
    }
    
    @objc func remoteControliPhone() {
        initializeFlightMode()
        
        let ac = UIAlertController(title: "Control iPhone func", message: nil, preferredStyle: .alert)
        let ARAction = UIAlertAction(title: "Enter AR Mode", style: .default, handler: enterAR)
        let poseAction = UIAlertAction(title: "Toggle position", style: .default, handler: positionButtonPressed)
        let pointsAction = UIAlertAction(title: "Toggle points", style: .default, handler: pointButtonPressed)
        
//        if self.UDPStateLabel.backgroundColor != UIColor.green {
//            ARAction.isEnabled = false
//            poseAction.isEnabled = false
//            pointsAction.isEnabled = false
//        }
        
        ac.addAction(ARAction)
        ac.addAction(poseAction)
        ac.addAction(pointsAction)
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(ac, animated: true, completion: nil)
    }
    
    // iPhone의 onEnterAR, Position Button 실행
    @objc func enterAR(_ action: UIAlertAction) {
        sendToClient(message: "onEnterAR")
    }
    
    @objc func positionButtonPressed(_ action: UIAlertAction) {
        sendToClient(message: "positionButtonPressed")
    }
    
    @objc func pointButtonPressed(_ action: UIAlertAction) {
        sendToClient(message: "pointButtonPressed")
    }
}

