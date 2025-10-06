# SmartDash Architecture Diagrams

## 1. Detailed Component Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              SMARTDASH SYSTEM                                   │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────┐                    ┌─────────────────┐                    ┌─────────────────┐
│   HARDWARE      │                    │     CLOUD       │                    │   MOBILE APP    │
│    LAYER        │                    │    BACKEND      │                    │    LAYER        │
│                 │                    │                 │                    │                 │
│ ┌─────────────┐ │                    │ ┌─────────────┐ │                    │ ┌─────────────┐ │
│ │   ESP32     │ │                    │ │  Firebase   │ │                    │ │  Flutter    │ │
│ │Microcontroller│ │                    │ │  Project    │ │                    │ │   App       │ │
│ │             │ │                    │ │             │ │                    │ │             │ │
│ │ ┌─────────┐ │ │                    │ │ ┌─────────┐ │ │                    │ │ ┌─────────┐ │ │
│ │ │   CPU   │ │ │                    │ │ │Realtime │ │ │                    │ │ │   UI    │ │ │
│ │ │   RAM   │ │ │                    │ │ │Database │ │ │                    │ │ │ Pages   │ │ │
│ │ │  Flash  │ │ │                    │ │ │         │ │ │                    │ │ │Widgets  │ │ │
│ │ └─────────┘ │ │                    │ │ └─────────┘ │ │                    │ │ └─────────┘ │ │
│ └─────────────┘ │                    │ └─────────────┘ │                    │ └─────────────┘ │
│                 │                    │                 │                    │                 │
│ ┌─────────────┐ │                    │ ┌─────────────┐ │                    │ ┌─────────────┐ │
│ │   Sensors   │ │                    │ │  Firebase   │ │                    │ │  Services   │ │
│ │             │ │                    │ │    Auth     │ │                    │ │             │ │
│ │ ┌─────────┐ │ │                    │ │             │ │                    │ │ ┌─────────┐ │ │
│ │ │  DHT22  │ │ │                    │ │ ┌─────────┐ │ │                    │ │ │   Auth  │ │ │
│ │ │(Temp/Hum)│ │ │                    │ │ │  Email  │ │ │                    │ │ │ Service │ │ │
│ │ └─────────┘ │ │                    │ │ │Password │ │ │                    │ │ └─────────┘ │ │
│ │             │ │                    │ │ │  JWT    │ │ │                    │ │             │ │
│ │ ┌─────────┐ │ │                    │ │ └─────────┘ │ │                    │ │ ┌─────────┐ │ │
│ │ │  SCD41  │ │ │                    │ └─────────────┘ │                    │ │ │   Data  │ │ │
│ │ │  (CO2)  │ │ │                    │                 │                    │ │ │ Service │ │ │
│ │ └─────────┘ │ │                    │ ┌─────────────┐ │                    │ │ └─────────┘ │ │
│ └─────────────┘ │                    │ │  Firebase   │ │                    │ │             │ │
│                 │                    │ │   Cloud     │ │                    │ │ ┌─────────┐ │ │
│ ┌─────────────┐ │                    │ │  Functions   │ │                    │ │ │Background│ │ │
│ │   Network   │ │                    │ │             │ │                    │ │ │ Service  │ │ │
│ │             │ │                    │ │ ┌─────────┐ │ │                    │ │ └─────────┘ │ │
│ │ ┌─────────┐ │ │                    │ │ │ Webhook │ │ │                    │ └─────────────┘ │
│ │ │  WiFi   │ │ │                    │ │ │ Triggers│ │ │                    │                 │
│ │ │ Module  │ │ │                    │ │ └─────────┘ │ │                    │ ┌─────────────┐ │
│ │ └─────────┘ │ │                    │ └─────────────┘ │                    │ │  Local      │ │
│ └─────────────┘ │                    │                 │                    │ │  Storage    │ │
└─────────────────┘                    └─────────────────┘                    │ ┌─────────┐ │ │
                                                                               │ │SharedPref│ │ │
                                                                               │ │  Cache   │ │ │
                                                                               │ └─────────┘ │ │
                                                                               └─────────────┘ │
                                                                                              │
                                                                               ┌─────────────┐ │
                                                                               │ Notification│ │ │
                                                                               │   Services  │ │ │
                                                                               │             │ │ │
                                                                               │ ┌─────────┐ │ │ │
                                                                               │ │Telegram │ │ │ │
                                                                               │ │   Bot   │ │ │ │
                                                                               │ └─────────┘ │ │ │
                                                                               │             │ │ │
                                                                               │ ┌─────────┐ │ │ │
                                                                               │ │  Email  │ │ │ │
                                                                               │ │ Service │ │ │ │
                                                                               │ └─────────┘ │ │ │
                                                                               └─────────────┘ │
                                                                                              │
                                                                               ┌─────────────┐ │
                                                                               │   State     │ │ │
                                                                               │ Management  │ │ │
                                                                               │             │ │ │
                                                                               │ ┌─────────┐ │ │ │
                                                                               │ │ Provider│ │ │ │
                                                                               │ │ Pattern │ │ │ │
                                                                               │ └─────────┘ │ │ │
                                                                               └─────────────┘ │
                                                                                              └─────────────────┘
```

## 2. Data Flow Sequence Diagrams

### 2.1 Sensor Data Collection Flow

```mermaid
sequenceDiagram
    participant ESP32 as ESP32 Device
    participant DHT22 as DHT22 Sensor
    participant SCD41 as SCD41 Sensor
    participant Firebase as Firebase Database
    participant App as Flutter App
    participant UI as User Interface

    Note over ESP32,UI: Automatic Data Collection (Every 5 minutes)
    
    ESP32->>DHT22: Request Temperature & Humidity
    DHT22->>ESP32: Return temp, humidity values
    
    ESP32->>SCD41: Check Data Ready
    SCD41->>ESP32: Data Ready Status
    
    ESP32->>SCD41: Request CO2 Reading
    SCD41->>ESP32: Return CO2 value
    
    ESP32->>ESP32: Process & Validate Data
    
    ESP32->>Firebase: Upload Sensor Data
    Firebase->>ESP32: Confirm Receipt
    
    Firebase->>App: Real-time Data Update
    App->>UI: Update Dashboard Display
    
    Note over ESP32,UI: End of Automatic Collection
```

### 2.2 Manual Refresh Flow

```mermaid
sequenceDiagram
    participant User as User
    participant App as Flutter App
    participant Firebase as Firebase Database
    participant ESP32 as ESP32 Device
    participant Sensors as Sensors
    participant UI as User Interface

    User->>App: Tap Refresh Button
    App->>Firebase: Create Refresh Request
    Firebase->>App: Confirm Request Created
    
    loop Every 5 seconds
        ESP32->>Firebase: Check for Pending Requests
        Firebase->>ESP32: Return Pending Request
    end
    
    ESP32->>Sensors: Read Current Values
    Sensors->>ESP32: Return Sensor Data
    
    ESP32->>Firebase: Upload New Data
    Firebase->>ESP32: Confirm Receipt
    
    ESP32->>Firebase: Update Request Status to "Completed"
    Firebase->>App: Real-time Status Update
    
    App->>UI: Update Dashboard with New Data
    App->>User: Show Success Message
```

### 2.3 User Authentication Flow

```mermaid
sequenceDiagram
    participant User as User
    participant App as Flutter App
    participant Local as Local Storage
    participant Firebase as Firebase Auth
    participant Database as Firebase Database
    participant UI as User Interface

    User->>App: Enter Credentials
    App->>App: Validate Input Format
    
    alt Remember Me Checked
        App->>Local: Save Credentials
    end
    
    App->>Firebase: Authenticate User
    Firebase->>App: Return JWT Token
    
    App->>Database: Fetch User Profile
    Database->>App: Return User Data
    
    App->>App: Set User Role & Permissions
    App->>UI: Navigate to Home Page
    
    alt Auto-login on App Launch
        App->>Local: Check Saved Credentials
        Local->>App: Return Saved Data
        App->>Firebase: Auto-authenticate
        Firebase->>App: Return Token
        App->>UI: Auto-navigate to Home
    end
```

### 2.4 Notification Flow

```mermaid
sequenceDiagram
    participant Sensors as Sensors
    participant ESP32 as ESP32 Device
    participant Firebase as Firebase Database
    participant App as Flutter App
    participant Telegram as Telegram Bot
    participant Email as Email Service
    participant User as User

    Sensors->>ESP32: High CO2 Level Detected
    ESP32->>Firebase: Upload Alert Data
    
    Firebase->>App: Real-time Alert Update
    App->>App: Check Notification Settings
    
    alt Telegram Notifications Enabled
        App->>Telegram: Send Alert Message
        Telegram->>User: Deliver Notification
    end
    
    alt Email Notifications Enabled
        App->>Email: Send Alert Email
        Email->>User: Deliver Email
    end
    
    App->>App: Show Local Notification
    App->>User: Display In-app Alert
```

## 3. Database Schema Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              FIREBASE DATABASE SCHEMA                           │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│                              sensor_data                                        │
├─────────────────────────────────────────────────────────────────────────────────┤
│ 1703123456789 (timestamp)                                                      │
│ ├── co2: 450                                                                   │
│ ├── temperature: 25.5                                                          │
│ ├── humidity: 60.2                                                             │
│ └── source: "auto"                                                             │
│                                                                                 │
│ 1703123516789 (timestamp)                                                      │
│ ├── co2: 480                                                                   │
│ ├── temperature: 25.8                                                          │
│ ├── humidity: 61.0                                                             │
│ └── source: "manual"                                                           │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│                            refresh_requests                                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│ request_001                                                                     │
│ ├── id: "request_001"                                                          │
│ ├── status: "completed"                                                        │
│ ├── timestamp: 1703123456789                                                   │
│ └── completed_at: 1703123457000                                                │
│                                                                                 │
│ request_002                                                                     │
│ ├── id: "request_002"                                                          │
│ ├── status: "pending"                                                          │
│ └── timestamp: 1703123500000                                                   │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│                                 users                                           │
├─────────────────────────────────────────────────────────────────────────────────┤
│ user_001                                                                        │
│ ├── email: "admin@smartdash.com"                                               │
│ ├── role: "admin"                                                              │
│ ├── created_at: 1703000000000                                                  │
│ └── preferences: {                                                              │
│     "theme": "dark",                                                            │
│     "notifications": true,                                                      │
│     "telegram_enabled": true                                                    │
│   }                                                                             │
│                                                                                 │
│ user_002                                                                        │
│ ├── email: "user@smartdash.com"                                                │
│ ├── role: "user"                                                               │
│ ├── created_at: 1703000000000                                                  │
│ └── preferences: {                                                              │
│     "theme": "light",                                                           │
│     "notifications": true,                                                      │
│     "telegram_enabled": false                                                   │
│   }                                                                             │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│                            notifications                                        │
├─────────────────────────────────────────────────────────────────────────────────┤
│ notification_001                                                                │
│ ├── type: "high_co2"                                                           │
│ ├── message: "CO2 levels are high: 1200 ppm"                                   │
│ ├── timestamp: 1703123456789                                                   │
│ ├── user_id: "user_001"                                                        │
│ └── read: false                                                                │
└─────────────────────────────────────────────────────────────────────────────────┘
```

## 4. Security Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              SECURITY LAYERS                                   │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   CLIENT        │    │   NETWORK       │    │   SERVER        │    │   DATA          │
│   SECURITY      │    │   SECURITY      │    │   SECURITY      │    │   SECURITY      │
│                 │    │                 │    │                 │    │                 │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
│ │ Input       │ │    │ │ HTTPS/TLS   │ │    │ │ Firebase    │ │    │ │ Database    │ │
│ │ Validation  │ │    │ │ Encryption  │ │    │ │ Auth        │ │    │ │ Encryption  │ │
│ └─────────────┘ │    │ └─────────────┘ │    │ └─────────────┘ │    │ └─────────────┘ │
│                 │    │                 │    │                 │    │                 │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
│ │ Local       │ │    │ │ Certificate │ │    │ │ JWT Token   │ │    │ │ Access      │ │
│ │ Storage     │ │    │ │ Validation  │ │    │ │ Validation  │ │    │ │ Control     │ │
│ │ Encryption  │ │    │ └─────────────┘ │    │ └─────────────┘ │    │ └─────────────┘ │
│ └─────────────┘ │    │                 │    │                 │    │                 │
│                 │    │ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
│ ┌─────────────┐ │    │ │ Rate        │ │    │ │ Role-based  │ │    │ │ Backup      │ │
│ │ Secure      │ │    │ │ Limiting    │ │    │ │ Access      │ │    │ │ & Recovery  │ │
│ │ Logout      │ │    │ └─────────────┘ │    │ │ Control     │ │    │ └─────────────┘ │
│ └─────────────┘ │    └─────────────────┘    │ └─────────────┘ │    └─────────────────┘
└─────────────────┘                           └─────────────────┘
```

## 5. Deployment Architecture

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              DEPLOYMENT ENVIRONMENT                            │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────┐                    ┌─────────────────┐                    ┌─────────────────┐
│   DEVELOPMENT   │                    │     STAGING     │                    │   PRODUCTION    │
│   ENVIRONMENT   │                    │   ENVIRONMENT   │                    │   ENVIRONMENT   │
│                 │                    │                 │                    │                 │
│ ┌─────────────┐ │                    │ ┌─────────────┐ │                    │ ┌─────────────┐ │
│ │ Local       │ │                    │ │ Firebase    │ │                    │ │ Firebase    │ │
│ │ Firebase    │ │                    │ │ Emulator    │ │                    │ │ Production  │ │
│ │ Emulator    │ │                    │ │ Suite       │ │                    │ │ Services    │ │
│ └─────────────┘ │                    │ └─────────────┘ │                    │ └─────────────┘ │
│                 │                    │                 │                    │                 │
│ ┌─────────────┐ │                    │ ┌─────────────┐ │                    │ ┌─────────────┐ │
│ │ Flutter     │ │                    │ │ Test        │ │                    │ │ Google Play │ │
│ │ Debug Mode  │ │                    │ │ Devices     │ │                    │ │ Store       │ │
│ └─────────────┘ │                    │ └─────────────┘ │                    │ └─────────────┘ │
│                 │                    │                 │                    │                 │
│ ┌─────────────┐ │                    │ ┌─────────────┐ │                    │ ┌─────────────┐ │
│ │ ESP32       │ │                    │ │ ESP32       │ │                    │ │ ESP32       │ │
│ │ Test Board  │ │                    │ │ Staging     │ │                    │ │ Production  │ │
│ └─────────────┘ │                    │ └─────────────┘ │                    │ └─────────────┘ │
└─────────────────┘                    └─────────────────┘                    └─────────────────┘
                                                                                         │
                                                                                         │
                                                                               ┌─────────▼─────────┐
                                                                               │   APP STORES      │
                                                                               │                   │
                                                                               │ ┌─────────────┐   │
                                                                               │ │ Google Play │   │
                                                                               │ │ Store       │   │
                                                                               │ └─────────────┘   │
                                                                               │                   │
                                                                               │ ┌─────────────┐   │
                                                                               │ │ Apple App   │   │
                                                                               │ │ Store       │   │
                                                                               │ └─────────────┘   │
                                                                               └───────────────────┘
```

These diagrams provide a comprehensive visual representation of the SmartDash system architecture, showing the relationships between components, data flows, security layers, and deployment environments. 