<h1 align="center">
  <a href="https://github.com/She456/Drone-Scanner-Web"><img src="icon/icon@4x.png" alt="iPhone Drone Scanner" width="180"></a>
  <br>
  Drone Controller
  <br>
</h1>

<div align="center">
<strong>The official iPad application for planner‑driven UAV flight control and real‑time telemetry streaming in the Autonomous Scanning Drone project.</strong>
</div>

<br>

<p align="center">
  <a href="https://developer.apple.com/swift/"><img src="https://img.shields.io/badge/Swift-5.x-orange.svg" alt="Swift 5.x"></a>
  <a href="https://developer.dji.com/mobile-sdk/"><img src="https://img.shields.io/badge/SDK-DJI%20Mobile%20SDK-informational.svg" alt="SDK: DJI Mobile SDK"></a>
  <a href="https://developer.apple.com/ipados/"><img src="https://img.shields.io/badge/Platform-iPadOS-lightgrey.svg" alt="Platform: iPadOS"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License: MIT"></a>
</p>

<br>

An iPad controller app for UAVs (DJI) for our indoor autonomous scanning pipeline.
It receives **current pose** and **goal pose** from an external mapping/planning stack, computes control commands, and drives the drone accordingly.  

This repository is part of the **DART** open-source / open mechanical design project.

*Original code by [She456](https://github.com/She456).*

---

### Third-party & Upstream
This app is **based on** [dbaldwin/Mobile-SDK-iOS](https://github.com/dbaldwin/Mobile-SDK-iOS) (a fork of DJI’s iOS sample projects).  
**DJI Mobile SDK** usage follows DJI’s **EULA / Developer Policy**: https://developer.dji.com/policies/eula/  
**FFmpeg (LGPL v2.1)** is used **dynamically and unmodified** via DJI SDK/Widget:  
License & source/build info — https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html , https://github.com/dji-sdk/FFmpeg  
_Not affiliated with or endorsed by DJI._

---

## Requirements
- Xcode **15+**, iPadOS **17+** (physical device required)
- **DJI Mobile SDK** and **DJIWidget** (installed via CocoaPods)
- DJI **Developer account** & **App Key**
- Provisioning profile / Team ID for code signing

---

## Quick Start
1. **Install CocoaPods**
   Open Terminal and install CocoaPods:
   (If CocoaPods is already installed on your machine, you can skip this step.)
   
   ```bash
   sudo gem install cocoapods
   ```

   The installation may take a long time, please wait. For detailed steps and troubleshooting, please check [this guide](https://guides.cocoapods.org/using/getting-started.html#getting-started).
   
2. **Clone**
   ```bash
   git clone https://github.com/wrlab/DART-Drone-Controller.git
   cd DART-Drone-Controller
   ```

3. **Install dependencies (CocoaPods)**
   ```bash
   pod install
   open DroneController.xcworkspace

---

## Run Sample Code
Developers will need to setup the App Key by editing the sample code's info.plist, [after generating their unique App Key](https://developer.dji.com/mobile-sdk/documentation/quick-start/index.html#generate-an-app-key).

the DJISDKAppKey is present in the Info.plist - developers just need to add their unique key. In both cases developers will still need to update the Bundle Identifier.

> ⚠️ **Safety Notice**: Indoor flight is inherently risky. Use at your own risk. Follow local regulations, maintain safe distances, and prepare emergency procedures (hover/land, RTH).

---

## Sample Projects & Tutorials

Several iOS tutorials are provided as examples on how to use different features of the Mobile SDK and debug tools includes:

- [Application Activation and Aircraft Binding](http://developer.dji.com/mobile-sdk/documentation/ios-tutorials/ActivationAndBinding.html)
- [Getting Started with DJI UX SDK](http://developer.dji.com/mobile-sdk/documentation/ios-tutorials/UXSDKDemo.html)
- [Camera Application](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/index.html)
- [Photo and Video Playback Application](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/PlaybackDemo.html)
- [Media Manager Application](http://developer.dji.com/mobile-sdk/documentation/ios-tutorials/MediaManagerDemo.html)
- [MapView And Waypoint Application](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/GSDemo.html)
- [Panorama Appliation](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/PanoDemo.html)
- [TapFly and ActiveTrack Appliation](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/P4MissionsDemo.html)
- [Simulator Application](http://developer.dji.com/mobile-sdk/documentation/ios-tutorials/SimulatorDemo.html)
- [GEO System Application](http://developer.dji.com/mobile-sdk/documentation/ios-tutorials/GEODemo.html)
- [Using the Bridge App](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/BridgeAppDemo.html)
- [Using the Remote Logger](https://developer.dji.com/mobile-sdk/documentation/ios-tutorials/RemoteLoggerDemo.html)

## Learn More about DJI Products and the Mobile SDK

Please visit [DJI Mobile SDK Documentation](https://developer.dji.com/mobile-sdk/documentation/introduction/index.html) for more details.

## SDK API Reference

[**iOS SDK API Documentation**](http://developer.dji.com/api-reference/ios-api/index.html)
