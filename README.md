# motionsensor_all_ggez

[![pub package](https://img.shields.io/pub/v/motionsensor_all_ggez.svg)](https://pub.dev/packages/motionsensor_all_ggez)
[![Flutter](https://img.shields.io/badge/Flutter-Supported-blue.svg)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-android-green.svg)](https://android.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A lightweight, all-in-one Flutter plugin providing instant, strongly typed access to **every Android motion sensor parameter**—both physical hardware capabilities and live sensor readings. Access everything with zero hassle: `bundle.accelerometer.reading?.x`.

---

## ✨ Features

* 🚀 **One-Stop Access**: Fetch all Android motion sensors in a single, strongly typed `MotionSensorBundle`.
* 📊 **Full Parameter Metadata**: Access sensor resolution, vendor name, power consumption, maximum range, reporting modes, and direct memory channel support.
* 📈 **Live Readings**: Easily read $X, Y, Z$ axes and $W$ rotation vectors without tedious parsing.
* 🔄 **Built-in Refresh**: Trigger a manual hardware re-registration and state refresh with one method call.
* 🛡️ **Normal Protection Level**: Works out of the box without requiring dangerous runtime permissions.

---

## 🎯 Supported Motion Sensors

| Sensor Type | Enum / Identifier | Description |
| :--- | :--- | :--- |
| **Accelerometer** | `accelerometer` | Acceleration force along physical axes (including gravity). |
| **Accelerometer (Uncalibrated)** | `accelerometerUncalibrated` | Raw acceleration without factory offset compensation. |
| **Gyroscope** | `gyroscope` | Rate of rotation around physical axes. |
| **Gyroscope (Uncalibrated)** | `gyroscopeUncalibrated` | Rotational speed without drift compensation. |
| **Gravity** | `gravity` | Isolates the direction and force of gravity. |
| **Linear Acceleration** | `linearAcceleration` | Measures user-driven movement (acceleration minus gravity). |
| **Rotation Vector** | `rotationVector` | Orientation derived from accelerometer, gyroscope, and magnetometer. |
| **Game Rotation Vector** | `gameRotationVector` | Orientation vector ignoring Earth's magnetic field (ideal for games). |
| **Significant Motion** | `significantMotion` | Detects large movements (e.g., walking, driving, or shaking). |

---

## 📦 Installation

Add `motionsensor_all_ggez` to your project's `pubspec.yaml`:

```bash
flutter pub add motionsensor_all_ggez