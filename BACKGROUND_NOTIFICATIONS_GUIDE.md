# SmartDash Background Notifications Guide

## Overview
This guide explains how to use **background notifications** in SmartDash without requiring Firebase Cloud Functions or the Blaze plan. The system uses **WorkManager** to periodically check sensor data and show local notifications even when the app is closed.

## What's Been Implemented

### 1. **WorkManager Integration**
- **Package**: `workmanager: ^0.5.2`
- **Purpose**: Handles background tasks and periodic sensor checking
- **Frequency**: Checks every 15 minutes when enabled

### 2. **Background Service** (`lib/services/background_service.dart`)
- **Periodic Task**: Runs every 15 minutes to check sensor data
- **Threshold Monitoring**: Checks CO₂, Temperature, and Humidity levels
- **Local Notifications**: Shows system notifications when thresholds are exceeded
- **Error Handling**: Graceful error handling for background operations

### 3. **Android Configuration**
- **Permissions**: Added background processing permissions
- **Foreground Service**: Support for background operations
- **Battery Optimization**: Request to ignore battery optimization

### 4. **Settings Integration**
- **Background Notifications Toggle**: Enable/disable background monitoring
- **Settings Persistence**: Preferences saved locally
- **Individual Sensor Controls**: Control alerts for each sensor type

## How It Works

### **Background Task Flow**:

1. **WorkManager Initialization**:
   - App starts and initializes WorkManager
   - Registers periodic task to run every 15 minutes

2. **Background Execution**:
   - WorkManager runs the task even when app is closed
   - Connects to Firebase Database to get latest sensor data

3. **Threshold Checking**:
   - CO₂ > 1000 ppm
   - Temperature > 35°C
   - Humidity < 60%

4. **Notification Generation**:
   - If thresholds exceeded, shows local notification
   - Notification appears in system notification bar
   - Includes sensor value and alert message

### **User Controls**:

- **Enable/Disable Background Notifications**: Master switch in Settings
- **Individual Sensor Alerts**: Control alerts for each sensor type
- **Settings Persistence**: Preferences are saved locally

## Setup Instructions

### **Step 1: Install Dependencies**
```bash
flutter pub get
```

### **Step 2: Run the App**
```bash
flutter run
```

### **Step 3: Configure Settings**
1. **Open Settings** in the app
2. **Enable "Background Notifications"**
3. **Configure individual sensor alerts** as needed

### **Step 4: Test Background Notifications**
1. **Grant notification permissions** when prompted
2. **Close the app completely** (not just minimize)
3. **Wait for sensor data** that exceeds thresholds
4. **Check for system notifications** in notification bar

## Features

### ✅ **What Works**:
- **Background monitoring** every 15 minutes
- **System notifications** when app is closed
- **Individual sensor control** (CO₂, Temperature, Humidity)
- **Settings persistence** across app restarts
- **Error handling** for network issues
- **Battery optimization** requests

### ⚠️ **Limitations**:
- **15-minute minimum interval** (Android restriction)
- **May be delayed** by system battery optimization
- **Requires internet connection** for sensor data
- **Android only** (iOS has different background restrictions)

## Troubleshooting

### **Common Issues**:

1. **Notifications not appearing**:
   - Check notification permissions in device settings
   - Ensure "Background Notifications" is enabled in app settings
   - Check if battery optimization is blocking the app

2. **Background tasks not running**:
   - Go to device Settings → Apps → SmartDash → Battery
   - Disable battery optimization for SmartDash
   - Ensure app has background permissions

3. **Delayed notifications**:
   - Android may delay background tasks for battery optimization
   - Check if device is in battery saver mode
   - Consider reducing check frequency (requires code modification)

### **Debug Information**:
- Check console logs for WorkManager task execution
- Monitor Firebase Database for sensor data updates
- Verify notification channels are created

## Configuration Options

### **Modify Check Frequency**:
In `lib/services/background_service.dart`, change:
```dart
frequency: const Duration(minutes: 15), // Change this value
```

**Note**: Android has a minimum 15-minute restriction for periodic tasks.

### **Modify Thresholds**:
In `lib/services/background_service.dart`, change:
```dart
if (co2Value > 1000) // Change threshold
if (tempValue > 35)  // Change threshold
if (humidityValue < 60) // Change threshold
```

### **Customize Notification Content**:
Modify the message format in the alert creation:
```dart
'message': 'High CO₂ Level: ${co2Value.toStringAsFixed(0)} ppm',
```

## Performance Considerations

### **Battery Impact**:
- **Minimal impact** due to 15-minute intervals
- **Network calls** only when thresholds are exceeded
- **Efficient data fetching** (only latest sensor reading)

### **Data Usage**:
- **Low data usage** (only sensor data queries)
- **No continuous streaming** or background data

### **System Resources**:
- **Lightweight background processing**
- **Automatic cleanup** of completed tasks
- **Error recovery** for failed operations

## Security

### **Data Privacy**:
- **No data sent to external servers** (except Firebase Database)
- **Local notification processing**
- **No tracking or analytics** in background tasks

### **Permissions**:
- **Minimal permissions** required
- **User-controlled** background processing
- **Transparent** notification system

## Support

If you encounter issues:
1. Check the console logs for WorkManager execution
2. Verify notification permissions are granted
3. Ensure background notifications are enabled in settings
4. Check device battery optimization settings

The background notification system is now fully functional and provides real-time environmental alerts even when the app is closed! 