//
//  GraphViewController.swift
//  DJISDKSwiftDemo
//
//  Created by KIST on 2024/06/03.
//  Copyright © 2024 DJI. All rights reserved.
//

import Foundation
import DGCharts

class GraphViewController: UIViewController {
    let aTextField = UITextField()
    let bTextField = UITextField()
    let drawButton = UIButton(type: .system)
    let chartView = LineChartView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.8, alpha: 0.8)

        aTextField.placeholder = "Enter a"
        aTextField.borderStyle = .roundedRect
        aTextField.frame = CGRect(x: 20, y: 50, width: 200, height: 40)
        view.addSubview(aTextField)
        
        bTextField.placeholder = "Enter b"
        bTextField.borderStyle = .roundedRect
        bTextField.frame = CGRect(x: 20, y: 100, width: 200, height: 40)
        view.addSubview(bTextField)

        drawButton.setTitle("Draw Graph", for: .normal)
        drawButton.addTarget(self, action: #selector(drawGraph), for: .touchUpInside)
        drawButton.frame = CGRect(x: 20, y: 150, width: 200, height: 50)
        view.addSubview(drawButton)
        
        chartView.frame = CGRect(x: 20, y: 220, width: 300, height: 300)
        view.addSubview(chartView)
    }

    @objc func drawGraph() {
        guard let aText = aTextField.text, let a = Double(aText),
              let bText = bTextField.text, let b = Double(bText) else {
            return
        }
        
        let entries = (0..<100).map { i -> ChartDataEntry in
            let x = Double(i)
            let y = a * x + b
            return ChartDataEntry(x: x, y: y)
        }
        
        let dataSet = LineChartDataSet(entries: entries, label: "y = \(a)x + \(b)")
        let data = LineChartData(dataSet: dataSet)
        
        chartView.data = data
    }
}
