import Foundation
import Network
import Metal

extension ScanViewController {
    
    func setupUDPListener() {
        let params = NWParameters.udp
        listener = try? NWListener(using: params, on: portUDP) // Port number you choose
        
        listener?.stateUpdateHandler = { newState in
            switch newState {
            case .ready:
                self.startListening()
            default:
                break
            }
        }
        
        listener?.start(queue: .main)
    }
    
    func startListening() {
        listener?.newConnectionHandler = { newConnection in
            newConnection.receiveMessage { data, _, _, _ in
                if let data = data, let receivedString = String(data: data, encoding: .utf8) {
                    print("Received data: \(receivedString)")
                }
            }
        }
    }
    
    
    func setupUDP() {
//        connectToUDP(hostUDP, portUDP)
        // let receiveTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(receivePoseUDP), userInfo: nil, repeats: true)
//        receivePoseUDP()
        setupUDPListener()
        
    }
    
    func connectToUDP(_ hostUDP: NWEndpoint.Host, _ portUDP: NWEndpoint.Port) {
        
        self.connection = NWConnection(host: hostUDP, port: portUDP, using: .udp)
        
        self.connection?.stateUpdateHandler = { (newState) in
            print("This is stateUpdateHandler:")
            switch (newState) {
            case .ready:
                print("State: Ready\n")
            case .setup:
                print("State: Setup\n")
            case .cancelled:
                print("State: Cancelled\n")
            case .preparing:
                print("State: Preparing\n")
            default:
                print("ERROR! State not defined!\n")
            }
        }
         
        self.connection?.start(queue: .global())
    }
    
    func sendUDP(_ content: Data) {
        self.connection?.send(content: content, completion: NWConnection.SendCompletion.contentProcessed(({ (NWError) in
            if (NWError == nil) {
                print("Data was sent to UDP")
            } else {
                print("ERROR! Error when data (Type: Data) sending. NWError: \n \(NWError!)")
            }
        })))
    }
    
    func sendUDP(_ content: String) {
        let contentToSendUDP = content.data(using: String.Encoding.utf8)
        self.connection?.send(content: contentToSendUDP, completion: NWConnection.SendCompletion.contentProcessed(({ (NWError) in
            if (NWError == nil) {
                print("Data was sent to UDP")
            } else {
                print("ERROR! Error when data (Type: Data) sending. NWError: \n \(NWError!)")
            }
        })))
    }
    
    func sendPoseUDP(x: Float, y: Float, z: Float, yaw: Float) {
        var byteBuffer = [UInt8]()

        // Convert each float value to bytes (littelEndian)
        let xBytes = withUnsafeBytes(of: x) { Data($0) }
        let yBytes = withUnsafeBytes(of: y) { Data($0) }
        let zBytes = withUnsafeBytes(of: z) { Data($0) }
        let yawBytes = withUnsafeBytes(of: yaw) { Data($0) }

        // Append the bytes to the buffer
        byteBuffer += xBytes
        byteBuffer += yBytes
        byteBuffer += zBytes
        byteBuffer += yawBytes

        // Convert the buffer to Data
        let poseData = Data(byteBuffer)

        // Send the data using the existing sendUDP function
        sendUDP(poseData)
    }
    
    func receiveUDP() {
        self.connection?.receiveMessage { (data, context, isComplete, error) in
            if (isComplete) {
                print("Receive is complete")
                if (data != nil) {
                    let backToString = String(decoding: data!, as: UTF8.self)
                    print("Received message: \(backToString)")
                } else {
                    print("Data == nil")
                }
            }
        }
    }
    
    @objc func receivePoseUDP() {
        self.connection?.receiveMessage { (data, context, isComplete, error) in
            if let receivedData = data, receivedData.count == MemoryLayout<Float>.size * 4 {
                var x: Float = 0.0
                var y: Float = 0.0
                var z: Float = 0.0
                var yaw: Float = 0.0
                
                _ = withUnsafeMutableBytes(of: &x) { receivedData.copyBytes(to: $0) }
                _ = withUnsafeMutableBytes(of: &y) { receivedData.dropFirst(MemoryLayout<Float>.size).copyBytes(to: $0) }
                _ = withUnsafeMutableBytes(of: &z) { receivedData.dropFirst(2 * MemoryLayout<Float>.size).copyBytes(to: $0) }
                _ = withUnsafeMutableBytes(of: &yaw) { receivedData.dropFirst(3 * MemoryLayout<Float>.size).copyBytes(to: $0) }
                
                print("Received pose: x=\(x), y=\(y), z=\(z), yaw=\(yaw)")
            } else {
                print("Received data is not of expected size")
            }
        }
    }
    
    
}
