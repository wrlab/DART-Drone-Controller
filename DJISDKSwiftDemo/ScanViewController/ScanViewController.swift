//
//  ScanViewController.swift
//  DJISDKSwiftDemo
//
//  Created by kist on 2023/05/24.
//  Copyright © 2023 DJI. All rights reserved.
//

import Foundation
import UIKit
import MultipeerConnectivity
import RBSManager
import Network
import CocoaAsyncSocket

class ScanViewController: UIViewController, UITextFieldDelegate {
    
    var timeSet: CFAbsoluteTime? = 0.0
    
    // MARK: UI
    @IBOutlet weak var PIDChart: UIStackView!
    @IBOutlet weak var coorChart: UIStackView!
    @IBOutlet weak var goalChart: UIStackView!
    @IBOutlet weak var disChart: UIStackView!

    @IBOutlet weak var map: UIView!
    @IBOutlet weak var droneIcon: UIImageView!
    @IBOutlet weak var goalIcon: UIImageView!
    @IBOutlet weak var goalWXRIcon: UIImageView!
    @IBOutlet weak var mapSizeLabel: UILabel!
    var mapSize: Int = 2 {
        didSet {
            mapSizeLabel.text = "±\(mapSize)m"
            
            placeInMap(icon: droneIcon, x: cx, y: cy, yaw: cyaw)
            placeInMap(icon: goalIcon, x: gx, y: gy, yaw: gyaw)
//            placeInMap(icon: goalWXRIcon, x: gx, y: gy, yaw: gyaw)
        }
    }
    
    private let warningLabel: UILabel = {
        let label = UILabel()
        label.textColor = .red
        label.font = UIFont.boldSystemFont(ofSize: 48)
        label.textAlignment = .center
        label.layer.borderColor = UIColor.red.cgColor // 테두리 색상 설정
        label.layer.borderWidth = 2.0
        label.isHidden = true // 처음에는 숨김 상태
        return label
    }()
    
    
    // MARK: DJI
    var flightController: DJIFlightController?
    
    // User clicks the enter, exit virtual sticks button
    @IBOutlet weak var enableVirtualSticks: UIButton!
    @IBAction func enableVirtualSticks(_ sender: UIButton) {
        setVirtualSticks(enabled: true)
    }
    @IBOutlet weak var disableVirtualSticks: UIButton!
    @IBAction func disableVirtualSticks(_ sender: UIButton) {
        setVirtualSticks(enabled: false)
    }
    
    @IBAction func takeOffButton(_ sender: UIButton) {
        takeOff()
    }
    @IBAction func landButton(_ sender: UIButton) {
        land()
    }
    
    
    // MARK: DJI - Status
    @IBOutlet weak var flightModeLabel: UILabel!
    @IBOutlet weak var virtualStickModeLabel: UILabel!
    @IBOutlet weak var virtualStickAdvancedLabel: UILabel!
    @IBOutlet weak var visionPositioningLabel: UILabel!
    @IBOutlet weak var collisionAvoidanceLabel: UILabel!
    
    @IBOutlet weak var sateliteLabel: UILabel!
    @IBOutlet weak var GPSLevelView: UIStackView!
    @IBOutlet weak var batteryLabel: UILabel!
    var batteryPercent: UInt = 100
    
    @IBOutlet weak var virtualStickAdvancedButton: UIButton!
    @IBAction func toggleVSAdvanced(_ sender: Any) {
        let value = !VSAEnabled!
        
        setVirtualStickAdvancedControl(enabled: value)
    }
    
    @IBOutlet weak var visionPositioningButton: UIButton!
    var onVisionPositioning: Bool? {
        didSet {
            visionPositioningButton.tintColor = (onVisionPositioning! ? UIColor.green : UIColor.red)
        }
    }
    @IBAction func toggleVP(_ sender: UIButton) {
        let value = !onVisionPositioning!
        
        setVisionPositioning(enabled: value)
    }
    
    @IBOutlet weak var collisionAvoidanceButton: UIButton!
    var onCollisionAvoidance: Bool? {
        didSet {
            collisionAvoidanceButton.tintColor = (onCollisionAvoidance! ? UIColor.green : UIColor.red)
        }
    }
    @IBAction func toggleCA(_ sender: UIButton) {
        let value = !onCollisionAvoidance!
        
        setCollisionAvoidance(enabled: value)
    }
    
    
    
    var VSEnabled: Bool? {
        didSet {
            virtualStickModeLabel.text = "Virtual Stick State = \(VSEnabled!)"
            virtualStickModeLabel.backgroundColor = (VSEnabled! ? UIColor.green : UIColor.red)
        }
    }
    
    var VSAEnabled: Bool? {
        didSet {
            virtualStickAdvancedLabel.text = "VS Advanced State"
            virtualStickAdvancedLabel.backgroundColor = (VSAEnabled! ? UIColor.green : UIColor.red)
        }
    }
    
    var VPEnabled : Bool? {
        didSet {
            visionPositioningLabel.text = "Vision Positioning State"
            visionPositioningLabel.backgroundColor = (VPEnabled! ? UIColor.green : UIColor.red)
        }
    }
    var CAEnabled: Bool? { //collisionAvoidanceLabel.backgroundColor 설정
        didSet {
            collisionAvoidanceLabel.text = "Collision Avoidance State"
            collisionAvoidanceLabel.backgroundColor = (CAEnabled! ? UIColor.green : UIColor.red)
        }
    }
    
    // MARK: Control
    weak var flightTimer: Timer?
    var setupFlightModeWorkItem: DispatchWorkItem?
    var flightMode: FLIGHT_MODE2?
    
    var startYaw: Float = 0
    
    var bl: Float = 0
    var blx: Float = 0 { // branch x length
        didSet {
            bl = powf(blx*blx + bly*bly + blz*blz, 1/2)
        }
    }
    var bly: Float = 0 { // branch y length
        didSet {
            bl = powf(blx*blx + bly*bly + blz*blz, 1/2)
        }
    }
    var blz: Float = 0 { // branch z length
        didSet {
            bl = powf(blx*blx + bly*bly + blz*blz, 1/2)
        }
    }
    
    // Button control
    var btnSpeed: Float = 0.0 {
        didSet {
            btnSpeedTextField.text = "btnSpeed : \(btnSpeed) m/s"
        }
    }
    
    @IBAction func hoveringButton(_ sender: UIButton) {
        hovering()
    }
    
    @IBAction func forwardButton(_ sender: UIButton) {
        forward()
    }
    
    @IBAction func backButton(_ sender: UIButton) {
        back()
    }
    
    @IBAction func rightButton(_ sender: UIButton) {
        right()
    }
    
    @IBAction func leftButton(_ sender: UIButton) {
        left()
    }
    
    @IBAction func upButton(_ sender: UIButton) {
        up()
    }
    
    @IBAction func downButton(_ sender: UIButton) {
        down()
    }
    
    @IBAction func turn_rightButton(_ sender: UIButton) {
        turn_right()
    }
    
    @IBAction func turn_leftButton(_ sender: UIButton) {
        turn_left()
    }
    
    @IBAction func go(_ sender: UIButton) {
        go()
    }
    
    @IBAction func emergencyButton(_ sender: UIButton) {
        emergencyHovering()
    }
    
    @IBAction func returnToHomeButton(_ sender: UIButton) {
        returnToHome()
    }
    
    // Send Control Data에 이용
    @IBOutlet weak var coorXLabel: UILabel!
    @IBOutlet weak var coorYLabel: UILabel!
    @IBOutlet weak var coorZLabel: UILabel!
    @IBOutlet weak var coorYawLabel: UILabel!
    
    var cx: Float = 0.0 {
        didSet {
            coorXLabel.text = "\(cx)"
            calculateDistance()
        }
    }
    var cy: Float = 0.0 {
        didSet {
            coorYLabel.text = "\(cy)"
            calculateDistance()
        }
    }
    var cz: Float = 0.0 {
        didSet {
            coorZLabel.text = "\(cz)"
            dz = gz - cz
        }
    }
    var cyaw: Float = 0.0 {
        didSet {
            coorYawLabel.text = "\(cyaw)"
            
            dyaw = normalizeAngle(gyaw - cyaw)
        }
    }
    
    @IBOutlet weak var goalXLabel: UITextField!
    @IBOutlet weak var goalYLabel: UITextField!
    @IBOutlet weak var goalZLabel: UITextField!
    @IBOutlet weak var goalYawLabel: UITextField!
    
    var gx: Float = 0.0 {
        didSet {
            goalXLabel.text = "\(gx)"
            placeInMap(icon: goalIcon, x: gx, y: gy, yaw: gyaw)
            calculateDistance()
            
            blx = gx - cx // branch length x 계산
            bl = powf(blx*blx + bly*bly + blz*blz, 1/2)
        }
    }
    var gy: Float = 0.0 {
        didSet {
            goalYLabel.text = "\(gy)"
            placeInMap(icon: goalIcon, x: gx, y: gy, yaw: gyaw)
            calculateDistance()
            
            bly = gy - cy // branch length y 계산
            bl = powf(blx*blx + bly*bly + blz*blz, 1/2)
        }
    }
    var gz: Float = 1.0 {
        didSet {
            goalZLabel.text = "\(gz)"
            placeInMap(icon: goalIcon, x: gx, y: gy, yaw: gyaw)
            dz = gz - cz
            
            blz = gz - cz // branch length z 계산
            bl = powf(blx*blx + bly*bly + blz*blz, 1/2)
        }
    }
    var gyaw: Float = 0.0 {
        didSet {
            goalYawLabel.text = "\(gyaw)"
            gyawSlider.value = gyaw
            placeInMap(icon: goalIcon, x: gx, y: gy, yaw: gyaw)
            
            dyaw = normalizeAngle(gyaw - cyaw)
        }
    }

    @IBOutlet weak var slider_gzLabel: UILabel!
    
    @IBOutlet weak var gzSlider: UISlider!
    @IBAction func gzSlider(_ sender: UISlider) {
        gz = round(sender.value) / 10
        slider_gzLabel.text = "\(gz)m"
    }
    
    @IBOutlet weak var slider_gyawLabel: UILabel!
    
    @IBOutlet weak var gyawSlider: UISlider!
    @IBAction func gyawSlider(_ sender: UISlider) {
        gyaw = round(sender.value / 5) * 5
        slider_gyawLabel.text = "\(round(sender.value / 5) * 5)\u{00B0}"
    }
    
    @IBOutlet weak var disXLabel: UILabel!
    @IBOutlet weak var disYLabel: UILabel!
    @IBOutlet weak var disZLabel: UILabel!
    @IBOutlet weak var disYawLabel: UILabel!
    
    var dx: Float = 0.0 {
        didSet {
            disXLabel.text = "\(dx)"
        }
    }
    var dy: Float = 0.0 {
        didSet {
            disYLabel.text = "\(dy)"
        }
    }
    var dz: Float = 0.0 {
        didSet {
            disZLabel.text = "\(dz)"
        }
    }
    var dyaw: Float = 0.0 {
        didSet {
            disYawLabel.text = "\(dyaw)"
        }
    }
    var MAX_YAW: Float = 20.0 // degree
    var dist: Float = 0.0
    
    func calculateDistance() {
        let dx1 = (gx - cx) * Float(__cospi(Double(cyaw)/180.0))
        let dx2 = (gx - cx) * Float(__sinpi(Double(cyaw)/180.0))
        let dy1 = (gy - cy) * Float(__cospi(Double(cyaw)/180.0))
        let dy2 = (gy - cy) * Float(__sinpi(Double(cyaw)/180.0))
        
        dx = dx1 - dy2 // right left control with roll (+sign = right)
        dy = dy1 + dx2 // forward back control with pitch (+sign = forward)
    }
    
    var hx: Float?
    var hy: Float?
    var hz: Float?
    var hyaw: Float?
    
    var dx_pre: Float = 0
    var dy_pre: Float = 0
    var vx_pre: Float = 0 //이인환
    var vy_pre: Float = 0 //이인환
    let dt: Float = 0.05
    
    // MARK: Waypoint Flight
    var wayPointMode: Bool = false
    var waypoints: [Waypoint] = [] {
        didSet { saveWaypoints(waypoints) }
    }
    var wayPointIndex = 0 {
        didSet {
            if waypoints.isEmpty { return }
            let w = waypoints[wayPointIndex]
            gx = w.x; gy = w.y; gz = w.z; gyaw = w.yaw
            NotificationCenter.default.post(name: .waypointIndexDidChange, object: nil,
                                                    userInfo: ["index": wayPointIndex])
        }
    }
    
    func loadWaypoints() -> [Waypoint] {
        guard let d = UserDefaults.standard.data(forKey: "waypoints.v1") else { return [] }
        return (try? JSONDecoder().decode([Waypoint].self, from: d)) ?? []
    }
    func saveWaypoints(_ arr: [Waypoint]) {
        if let d = try? JSONEncoder().encode(arr) { UserDefaults.standard.set(d, forKey: "waypoints.v1") }
    }
    
    @IBOutlet weak var wayPointModeButton: UIButton!
    @IBAction func wayPointModeButton(_ sender: UIButton) {
        let listVC = WaypointListViewController()
        listVC.configure(
            waypoints: waypoints,
            wayPointMode: wayPointMode,
            onModeChanged: { [weak self] newMode in
                guard let self = self else { return }
                self.wayPointMode = newMode
                self.debugWindow.append("WayPointMode : \(self.wayPointMode)")
                wayPointIndex = 0
            },
            onWaypointsChanged: { [weak self] newList in
                guard let self = self else { return }
                self.waypoints = newList
                // 현재 인덱스 보정 + 바로 적용
                if !self.waypoints.isEmpty {
                    self.wayPointIndex = min(self.wayPointIndex, self.waypoints.count - 1)
                }
            },
            onSelectIndex: { [weak self] idx in
                self?.wayPointIndex = idx
            },
            currentIndexProvider: { [weak self] in
                return self?.wayPointIndex
            },
            currentPoseProvider: { [weak self] in
                guard let s = self else { return nil }
                return Waypoint(x: s.cx, y: s.cy, z: s.cz, yaw: s.cyaw)
            }
        )

        // 네비게이션 바/툴바를 쓰기 위해 내비 컨테이너로 감싸서 표시
        let nav = UINavigationController(rootViewController: listVC)
        if #available(iOS 15.0, *) {
            if let sheet = nav.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }
        }
        present(nav, animated: true)
    }
    
    // MARK: PID UI
    @IBOutlet weak var P_xLabel: UILabel!
    @IBOutlet weak var I_xLabel: UILabel!
    @IBOutlet weak var D_xLabel: UILabel!
    @IBOutlet weak var ctrlXLabel: UILabel!
    
    @IBOutlet weak var P_yLabel: UILabel!
    @IBOutlet weak var I_yLabel: UILabel!
    @IBOutlet weak var D_yLabel: UILabel!
    @IBOutlet weak var ctrlYLabel: UILabel!
    
    var P_x: Float = 0.0 {
        didSet {
            P_xLabel.text = "\(P_x)"
        }
    }
    var I_x: Float = 0.0 {
        didSet {
            I_xLabel.text = "\(I_x)"
        }
    }
    var D_x: Float = 0.0 {
        didSet {
            D_xLabel.text = "\(D_x)"
        }
    }
    var ctrl_x: Float = 0.0 {
        didSet {
            ctrlXLabel.text = "\(ctrl_x)"
        }
    }
    
    var P_y: Float = 0.0 {
        didSet {
            P_yLabel.text = "\(P_y)"
        }
    }
    var I_y: Float = 0.0 {
        didSet {
            I_yLabel.text = "\(I_y)"
        }
    }
    var D_y: Float = 0.0 {
        didSet {
            D_yLabel.text = "\(D_y)"
        }
    }
    var ctrl_y: Float = 0.0 {
        didSet {
            ctrlYLabel.text = "\(ctrl_y)"
        }
    }
    
    var ctrl_z: Float = 0.0
    var ctrl_yaw: Float = 0.0
    
    @IBOutlet weak var KpLabel: UITextField!
    @IBOutlet weak var KiLabel: UITextField!
    @IBOutlet weak var KdLabel: UITextField!
    @IBOutlet weak var i_maxLabel: UITextField!
    
    var Kp: Float = 0.0 {
        didSet {
            KpLabel.text = "\(Kp)"
        }
    }
    var Ki: Float = 0.0 {
        didSet {
            KiLabel.text = "\(Ki)"
        }
    }
    var Kd: Float = 0.0 {
        didSet {
            KdLabel.text = "\(Kd)"
        }
    }
    var i_max: Float = 1.0 {
        didSet {
            i_maxLabel.text = "\(i_maxLabel)"
        }
    }
    
    // MARK: Parameter UI
    @IBOutlet weak var btnSpeedTextField: UITextField!
    var scaleFactorParam: Float = 4.0
    var scaleFactor: Float = 0.0
    var maxSpeedParam: Float = 0.5
    var maxSpeed: Float = 0.0
    var minSpeedParam: Float = 0.1
    var minSpeed: Float = 0.0
    
    // MARK: RBS
    weak var droneManager: RBSManager?
    weak var dronePublisher1: RBSPublisher?
    weak var dronePublisher2: RBSPublisher?
    weak var goalPointSubscriber: RBSSubscriber?
    weak var posePointSubscriber: RBSSubscriber?
    
    weak var testSubscriber: RBSSubscriber?

    var ROSSocketHost: String?
    var ROSConnectionTitle: String?
//
    @IBOutlet weak var ROSStateLabel: UILabel!
    
    // MARK: Cocoa UDP
    var socket: GCDAsyncUdpSocket!
    
    @IBOutlet weak var UDPStateLabel: UILabel!
    var iPadPort: UInt16!
    var iPhoneSocketHost: String!
    var iPhonePort: UInt16!
    
    var UDPConnectionButton: UIBarButtonItem!
    var remoteButton: UIBarButtonItem!
    
    
    // MARK: Debug test
    @IBOutlet weak var debugTextView: UITextView!
    var debugWindow: [String] = [] {
        didSet {
            debugTextView.text = debugWindow.joined(separator: "\n")
            
            let range = NSRange(location: debugTextView.text.count - 1, length: 1)
            debugTextView.scrollRangeToVisible(range)
        }
    }
    
    func highlightDebugLabel() {
        UIView.transition(with: self.debugTextView, duration: 0.4, options: .transitionCrossDissolve, animations: {
            self.debugTextView.backgroundColor = UIColor.yellow
        }) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                UIView.transition(with: self.debugTextView, duration: 0.4, options: .transitionCrossDissolve, animations: {
                    self.debugTextView.backgroundColor = UIColor.clear
                })
            }
        }
    }
    
    @IBAction func showControlFunction(_ sender: Any) {
        let alertController = UIAlertController(title: "Parameter", message: "", preferredStyle: .alert)
        alertController.addTextField { (textField) in
            textField.placeholder = "Scale Factor Param = \(self.scaleFactorParam)"
        }
        alertController.addTextField { (textField) in
            textField.placeholder = "minSpeed = \(self.minSpeedParam)"
        }
        alertController.addTextField { (textField) in
            textField.placeholder = "maxSpeed = \(self.maxSpeedParam)"
        }
        alertController.addTextField { (textField) in
            textField.placeholder = "MAX_YAW = \(self.MAX_YAW)"
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        let okAction = UIAlertAction(title: "OK", style: .default) { (action) in
            if let scaleFactor = Float(alertController.textFields?[0].text ?? "\(self.scaleFactor)") {
                self.scaleFactorParam = scaleFactor
            }
            if let minSpeed = Float(alertController.textFields?[1].text ?? "\(self.minSpeedParam)") {
                self.minSpeedParam = minSpeed
            }
            if let maxSpeed = Float(alertController.textFields?[2].text ?? "\(self.maxSpeedParam)") {
                self.maxSpeedParam = maxSpeed
            }
            if let MYAW = Float(alertController.textFields?[3].text ?? "\(self.MAX_YAW)") {
                self.MAX_YAW = MYAW
            }
        }

        alertController.addAction(cancelAction)
        alertController.addAction(okAction)

        present(alertController, animated: true, completion: nil)
    }
        
    override func viewDidLoad() {
        super.viewDidLoad()
    
        DJISetting()
        
        setupUI()
        
        setupRBS()
//        setupMC()
        setupCocoa()
    }
    // MARK: UI Style
    
    func getStyleColors() -> (borderColor: UIColor, backgroundColor: UIColor) {
        if self.traitCollection.userInterfaceStyle == .light {
            return (borderColor: .black, backgroundColor: .white)
        } else {
            return (borderColor: .white, backgroundColor: .black)
        }
    }
    
    func setStyle(to view: UIView, borderColor: UIColor, backgroundColor: UIColor) {
        view.layer.borderColor = borderColor.cgColor
        view.backgroundColor = backgroundColor
        view.layer.borderWidth = 2.0
        view.layer.cornerRadius = 10.0
        view.layer.masksToBounds = true
    }
    
    func setupUI() {
        let colors = getStyleColors()
//        setStyle(mcStateLabel)
        
        // setup Stackview
        [coorChart, goalChart, disChart, PIDChart, debugTextView].forEach { setStyle(to: $0, borderColor: colors.borderColor, backgroundColor: colors.backgroundColor) }
        
        // setup Label
        [UDPStateLabel, ROSStateLabel, flightModeLabel, virtualStickModeLabel, virtualStickAdvancedLabel, visionPositioningLabel, collisionAvoidanceLabel, sateliteLabel, batteryLabel].forEach {
            setStyle(to: $0, borderColor: colors.borderColor, backgroundColor: colors.backgroundColor)
        }
        
        // setup Textfield
        [GPSLevelView, btnSpeedTextField].forEach {
            setStyle(to: $0, borderColor: colors.borderColor, backgroundColor: colors.backgroundColor)
        }
        
        goalXLabel.delegate = self
        goalYLabel.delegate = self
        goalZLabel.delegate = self
        goalYawLabel.delegate = self
        
        KpLabel.delegate = self
        KiLabel.delegate = self
        KdLabel.delegate = self
        i_maxLabel.delegate = self
        
        btnSpeedTextField.delegate = self
        
        mapSize = 2
        btnSpeed = 0.5
        
        scaleFactor = scaleFactorParam
        maxSpeed = maxSpeedParam
        minSpeed = minSpeedParam
        
        // Waypoints 설정
        waypoints = loadWaypoints()
        
        
        // 네비게이션 바 초기화
        navigationItem.rightBarButtonItems = []
        
        // mapSize Slider 설정
        let slider = UISlider(frame: CGRect(x: 0, y: 0, width: self.map.frame.height, height: 30))
        slider.transform = CGAffineTransform(rotationAngle: CGFloat(-Double.pi / 2)) // Slider를 수직으로 세움
        slider.center.x = self.map.frame.origin.x + self.map.frame.width + slider.frame.width / 2 + 5
        slider.center.y = self.map.frame.origin.y + self.map.frame.height / 2
        
        slider.minimumValue = 1
        slider.maximumValue = 20
        slider.value = 2
        slider.isContinuous = true
        
        slider.addTarget(self, action: #selector(sliderValueChanged(_:)), for: .valueChanged)
        
        view.addSubview(slider)
        
        // StatusLabel
        initializeFlightMode()
        
        view.addSubview(warningLabel)
        warningLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            warningLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            warningLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        
        // 터치 제스처 추가
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture))
        view.addGestureRecognizer(tapGesture)
        
        // 키보드 옵저버 등록
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
    }
    
    @objc func sliderValueChanged(_ sender: UISlider) {
        self.mapSize = Int(round(sender.value))
    }
    
    func checkConditionAndShowWarning(withText text: String) {
        warningLabel.text = text
        warningLabel.isHidden = false
    }
    
    
    // MARK: UI Map Area
    func placeInMap(icon: UIImageView, x: Float, y: Float, yaw: Float) {
        
        let halfMapWidth = map.frame.width / 2
        let halfMapHeight = map.frame.height / 2
        icon.center.x = CGFloat(x) / CGFloat(mapSize) * halfMapWidth + halfMapWidth
        
        icon.center.y = self.map.frame.height - (CGFloat(y) / CGFloat(mapSize) * halfMapHeight + halfMapHeight)
        
        icon.transform = CGAffineTransform(rotationAngle: CGFloat(yaw / 180 * .pi))
    }
    
    // UI를 Touch할때 func
    override func touchesBegan(_ touches: Set<UITouch> , with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        
        let touch = touches.first!
        if touch.view == map {
            var location = touch.location(in: map)
            
            if location.x < goalIcon.frame.width / 2 {
                location.x = goalIcon.frame.width / 2
            } else if location.x > map.frame.width - goalIcon.frame.width / 2 {
                location.x = map.frame.width - goalIcon.frame.width / 2
            }
            
            if location.y < goalIcon.frame.height / 2 {
                location.y = goalIcon.frame.height / 2
            } else if location.y > map.frame.height - goalIcon.frame.height / 2 {
                location.y = map.frame.height - goalIcon.frame.height / 2
            }
            
            let halfMapWidth = map.frame.width / 2
            let halfMapHeight = map.frame.height / 2
            let ratioX = (location.x - halfMapWidth) / halfMapWidth * CGFloat(mapSize)
            let ratioY = (location.y - halfMapHeight) / halfMapHeight * CGFloat(mapSize)
            gx = Float(round(ratioX * 1000) / 1000)
            gy = Float(round(ratioY * (-1) * 1000) / 1000)
            
            return
        }
    }
    
    // UI를 Move할때 func
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        
        let touch = touches.first!
        if touch.view == map {
            var location = touch.location(in: map)
            
            if location.x < goalIcon.frame.width / 2 {
                location.x = goalIcon.frame.width / 2
            } else if location.x > map.frame.width - goalIcon.frame.width / 2 {
                location.x = map.frame.width - goalIcon.frame.width / 2
            }
            
            if location.y < goalIcon.frame.height / 2 {
                location.y = goalIcon.frame.height / 2
            } else if location.y > map.frame.height - goalIcon.frame.height / 2 {
                location.y = map.frame.height - goalIcon.frame.height / 2
            }
            
            let halfMapWidth = map.frame.width / 2
            let halfMapHeight = map.frame.height / 2
            let ratioX = (location.x - halfMapWidth) / halfMapWidth * CGFloat(mapSize)
            let ratioY = (location.y - halfMapHeight) / halfMapHeight * CGFloat(mapSize)
            gx = Float(round(ratioX * 1000) / 1000)
            gy = Float(round(ratioY * (-1) * 1000) / 1000)
            
            return
        }
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        initializeFlightMode()
        
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        
        let keyboardHeight = keyboardFrame.cgRectValue.height
        
        UIView.animate(withDuration: 0.3) {
            self.PIDChart.transform = CGAffineTransform(translationX: 0, y: -keyboardHeight)
            self.goalChart.transform = CGAffineTransform(translationX: 0, y: -keyboardHeight)
            self.btnSpeedTextField.transform = CGAffineTransform(translationX: 0, y: -keyboardHeight)
        }
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.3) {
            self.PIDChart.transform = .identity
            self.goalChart.transform = .identity
            self.btnSpeedTextField.transform = .identity
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.returnKeyType = .done
        
        if textField == btnSpeedTextField {
            textField.text = "\(btnSpeed)"
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        // Text가 float형이 아니면 다시 수정
        guard let text = textField.text,
              let value = Float(text) else {
            debugWindow.append("\(String(describing: textField.text)) is not float")
            textField.backgroundColor = UIColor.red
//            textField.becomeFirstResponder()
            return
        }
        
        textField.backgroundColor = nil
        
        if textField == goalXLabel {
            gx = value
        } else if textField == goalYLabel {
            gy = value
        } else if textField == goalZLabel {
            gz = value
        } else if textField == goalYawLabel {
            gyaw = value
        } else if textField == KpLabel {
            Kp = value
        } else if textField == KiLabel {
            Ki = value
        } else if textField == KdLabel {
            Kd = value
        } else if textField == i_maxLabel {
            i_max = value
        } else if textField == btnSpeedTextField {
            btnSpeed = value
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return true
    }
    
    @objc func handleTapGesture() {
        view.endEditing(true)
    }
    
}

struct Waypoint: Codable {
    var x: Float
    var y: Float
    var z: Float
    var yaw: Float
}

final class WaypointListViewController: UIViewController {

    private var onModeChanged: ((Bool) -> Void)?
    private var onWaypointsChanged: (([Waypoint]) -> Void)?
    private var onSelectIndex: ((Int) -> Void)?

    private var waypoints: [Waypoint] = []
    private var wayPointMode: Bool = false

    private var tableView: UITableView!
    private let modeSwitch = UISwitch()
    
    private var currentIndexProvider: (() -> Int?)?
    private let headerTitleLabel: UILabel = {
        let l = UILabel()
        l.font = .preferredFont(forTextStyle: .headline)
        l.textAlignment = .left
        return l
    }()
    
    private var currentPoseProvider: (() -> Waypoint?)?

    // 외부에서 초기 데이터/콜백 주입
    func configure(
        waypoints: [Waypoint],
        wayPointMode: Bool,
        onModeChanged: @escaping (Bool) -> Void,
        onWaypointsChanged: @escaping ([Waypoint]) -> Void,
        onSelectIndex: @escaping (Int) -> Void,
        currentIndexProvider: @escaping () -> Int?,
        currentPoseProvider: @escaping () -> Waypoint?
    ) {
        self.waypoints = waypoints
        self.wayPointMode = wayPointMode
        self.onModeChanged = onModeChanged
        self.onWaypointsChanged = onWaypointsChanged
        self.onSelectIndex = onSelectIndex
        self.currentIndexProvider = currentIndexProvider
        self.currentPoseProvider = currentPoseProvider
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Waypoints"
        view.backgroundColor = .systemBackground
        setupNavBar()
        setupTableView()
        setupHeader()
        updateHeader()
        
        NotificationCenter.default.addObserver(self,
                    selector: #selector(handleIndexChanged(_:)),
                    name: .waypointIndexDidChange, object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupNavBar() {
        let addBtn = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(didTapAdd))
        navigationItem.rightBarButtonItems = [addBtn, self.editButtonItem]

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(didTapClose)
        )
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.register(WaypointCell.self, forCellReuseIdentifier: "WaypointCell")
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func setupHeader() {
        let modeLabel = UILabel()
        modeLabel.text = "WayPoint Mode"
        modeLabel.font = .preferredFont(forTextStyle: .headline)

        modeSwitch.isOn = wayPointMode
        modeSwitch.addTarget(self, action: #selector(modeSwitchChanged(_:)), for: .valueChanged)

        let hstack = UIStackView(arrangedSubviews: [headerTitleLabel, UIView(), modeLabel, modeSwitch])
        hstack.axis = .horizontal
        hstack.spacing = 12
        hstack.alignment = .center

        let container = UIView()
        container.addSubview(hstack)
        hstack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hstack.leadingAnchor.constraint(equalTo: container.layoutMarginsGuide.leadingAnchor),
            hstack.trailingAnchor.constraint(equalTo: container.layoutMarginsGuide.trailingAnchor),
            hstack.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            hstack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),
        ])

        tableView.tableHeaderView = container
        // 헤더의 높이 계산을 위한 레이아웃 강제
        container.setNeedsLayout()
        container.layoutIfNeeded()
        let height = container.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).height
        var frame = container.frame
        frame.size.height = height
        container.frame = frame
        tableView.tableHeaderView = container
    }
    
    private func updateHeader() {
        if let idx = currentIndexProvider?() {
            headerTitleLabel.text = "Current: Waypoint #\(idx)"
        } else {
            headerTitleLabel.text = "Current: (none)"
        }
    }
    
    @objc private func handleIndexChanged(_ note: Notification) {
        updateHeader()
    }
    

    // MARK: - Actions

    @objc private func didTapAdd() {
        presentSetAlert(index: nil, current: nil)
    }

    @objc private func didTapClose() {
        dismiss(animated: true)
    }

    @objc private func modeSwitchChanged(_ sender: UISwitch) {
        wayPointMode = sender.isOn
        onModeChanged?(wayPointMode)
    }
    
    @objc private func fillFieldsFromCurrentPose() {
        guard let alert = self.presentedViewController as? UIAlertController,
              let fields = alert.textFields, fields.count == 4 else { return }

        let pose = currentPoseProvider?() ?? Waypoint(x: 0, y: 0, z: 1, yaw: 0)
        fields[0].text = String(pose.x)
        fields[1].text = String(pose.y)
        fields[2].text = String(pose.z)
        fields[3].text = String(pose.yaw)
    }

    @objc private func dismissKeyboardInAlert() {
        view.endEditing(true)
    }

    private func makeAccessoryToolbar() -> UIToolbar {
        let tb = UIToolbar()
        let fill = UIBarButtonItem(title: "현재 위치", style: .plain, target: self, action: #selector(fillFieldsFromCurrentPose))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "완료", style: .done, target: self, action: #selector(dismissKeyboardInAlert))
        tb.items = [fill, flex, done]
        tb.sizeToFit()
        return tb
    }

    private func presentSetAlert(index: Int?, current: Waypoint?) {
        let title = (index == nil) ? "Add Waypoint" : "Edit Waypoint #\(index!)"
        let alert = UIAlertController(title: title,
                                      message: "x, y, z, yaw (deg)을 입력하세요",
                                      preferredStyle: .alert)

        alert.addTextField { tf in
            tf.placeholder = "x (Float)"
            tf.keyboardType = .numbersAndPunctuation
            if let c = current { tf.text = String(c.x) }
        }
        alert.addTextField { tf in
            tf.placeholder = "y (Float)"
            tf.keyboardType = .numbersAndPunctuation
            if let c = current { tf.text = String(c.y) }
        }
        alert.addTextField { tf in
            tf.placeholder = "z (Float)"
            tf.keyboardType = .numbersAndPunctuation
            if let c = current { tf.text = String(c.z) }
        }
        alert.addTextField { tf in
            tf.placeholder = "yaw (deg, Float)"
            tf.keyboardType = .numbersAndPunctuation
            if let c = current { tf.text = String(c.yaw) }
        }
        let toolbar = makeAccessoryToolbar()
        alert.textFields?.forEach { $0.inputAccessoryView = toolbar }

        let save = UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard let self = self, let fields = alert?.textFields, fields.count == 4 else { return }
            guard
                let x = Float(fields[0].text ?? ""),
                let y = Float(fields[1].text ?? ""),
                let z = Float(fields[2].text ?? ""),
                let yaw = Float(fields[3].text ?? "")
            else {
                self.presentError("숫자를 정확히 입력하세요.")
                return
            }
            let wp = Waypoint(x: x, y: y, z: z, yaw: yaw)
            if let i = index {
                self.waypoints[i] = wp
                self.onWaypointsChanged?(self.waypoints)
                self.tableView.reloadRows(at: [IndexPath(row: i, section: 0)], with: .automatic)
            } else {
                let insertIndex = self.waypoints.count
                self.waypoints.append(wp)
                self.onWaypointsChanged?(self.waypoints)
                self.tableView.insertRows(at: [IndexPath(row: insertIndex, section: 0)], with: .automatic)
            }
        }

        alert.addAction(save)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func presentError(_ msg: String) {
        let a = UIAlertController(title: "입력 오류", message: msg, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }

    // 개별 Clear
    private func clear(at index: Int) {
        guard waypoints.indices.contains(index) else { return }
        waypoints.remove(at: index)
        onWaypointsChanged?(waypoints)
        tableView.deleteRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
        // 인덱스가 바뀌므로 나머지 행을 리로드(선택)
        tableView.reloadData()
    }
}

// MARK: - TableView
extension WaypointListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tv: UITableView, numberOfRowsInSection section: Int) -> Int {
        return waypoints.count
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    func tableView(_ tableView: UITableView,
                   moveRowAt sourceIndexPath: IndexPath,
                   to destinationIndexPath: IndexPath) {
        guard sourceIndexPath != destinationIndexPath else { return }
        let moved = waypoints.remove(at: sourceIndexPath.row)
        waypoints.insert(moved, at: destinationIndexPath.row)

        onWaypointsChanged?(waypoints)
    }
    
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }
    func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt indexPath: IndexPath) -> Bool {
        return false
    }

    func tableView(_ tv: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tv.dequeueReusableCell(withIdentifier: "WaypointCell", for: indexPath) as! WaypointCell
        let w = waypoints[indexPath.row]
        cell.configure(waypoint: w, isEditing: tv.isEditing)
        cell.updateTitle(number: indexPath.row)

        // 버튼 액션은 index 저장 금지 → 동작 시점에 현재 indexPath 재조회
        cell.onSet = { [weak self, weak tv, weak cell] in
            guard let self = self, let tv = tv, let cell = cell,
                  let ip = tv.indexPath(for: cell) else { return }
            self.presentSetAlert(index: ip.row, current: self.waypoints[ip.row])
        }
        cell.onClear = { [weak self, weak tv, weak cell] in
            guard let self = self, let tv = tv, let cell = cell,
                  let ip = tv.indexPath(for: cell) else { return }
            self.clear(at: ip.row)
        }
        return cell
    }

    // 행 탭 → 현재 인덱스로 선택(원치 않으면 이 메서드 내용 제거)
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onSelectIndex?(indexPath.row)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    override func setEditing(_ editing: Bool, animated: Bool) {
        super.setEditing(editing, animated: animated)
        tableView.setEditing(editing, animated: animated)

        if !editing {
            tableView.reloadData()
            updateHeader()
        }
    }
}

// MARK: - Cell: Set / Clear 버튼 내장
final class WaypointCell: UITableViewCell {
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let setButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)

    var onSet: (() -> Void)?
    var onClear: (() -> Void)?
    private var index: Int = 0

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 1

        setButton.setTitle("Set", for: .normal)
        clearButton.setTitle("Clear", for: .normal)
        setButton.addTarget(self, action: #selector(didTapSet), for: .touchUpInside)
        clearButton.addTarget(self, action: #selector(didTapClear), for: .touchUpInside)

        let textStack = UIStackView(arrangedSubviews: [titleLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let buttonStack = UIStackView(arrangedSubviews: [setButton, clearButton])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 8
        buttonStack.alignment = .center

        let hstack = UIStackView(arrangedSubviews: [textStack, UIView(), buttonStack])
        hstack.axis = .horizontal
        hstack.alignment = .center
        hstack.spacing = 12

        contentView.addSubview(hstack)
        hstack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hstack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            hstack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            hstack.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor, constant: 6),
            hstack.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor, constant: -6),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    func configure(waypoint: Waypoint, isEditing: Bool) {
        detailLabel.text = String(format: "x: %.3f, y: %.3f, z: %.3f, yaw: %.1f°",
                                  waypoint.x, waypoint.y, waypoint.z, waypoint.yaw)
        showsReorderControl = isEditing
    }

    func updateTitle(number: Int) {
        titleLabel.text = "Waypoint #\(number)"
    }

    @objc private func didTapSet()   { onSet?() }
    @objc private func didTapClear() { onClear?() }
}

extension Notification.Name {
    static let waypointIndexDidChange = Notification.Name("WaypointIndexDidChange")
}
