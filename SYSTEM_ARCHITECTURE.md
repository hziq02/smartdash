# SmartDash System Architecture Design

## Overview
SmartDash is an IoT-based environmental monitoring system that tracks CO₂ levels, temperature, and humidity in real-time. The system consists of hardware sensors, a mobile application, cloud backend, and notification services.

## System Architecture Diagram

```
┌─────────────────┐    WiFi    ┌─────────────────┐    HTTP/REST    ┌─────────────────┐
│   ESP32 Device  │ ────────── │   Firebase      │ ─────────────── │  Flutter Mobile │
│   (Hardware)    │            │   Backend       │                 │     App         │
│                 │            │                 │                 │                 │
│ ┌─────────────┐ │            │ ┌─────────────┐ │                 │ ┌─────────────┐ │
│ │   Sensors   │ │            │ │ Realtime    │ │                 │ │   UI Layer  │ │
│ │ - DHT22     │ │            │ │ Database    │ │                 │ │ - Pages     │ │
│ │ - SCD41     │ │            │ │             │ │                 │ │ - Widgets   │ │
│ └─────────────┘ │            │ └─────────────┘ │                 │ └─────────────┘ │
│                 │            │                 │                 │                 │
│ ┌─────────────┐ │            │ ┌─────────────┐ │                 │ ┌─────────────┐ │
│ │   WiFi      │ │            │ │  Firebase   │ │                 │ │  Services   │ │
│ │  Module     │ │            │ │  Auth       │ │                 │ │ - Auth      │ │
│ └─────────────┘ │            │ └─────────────┘ │                 │ │ - Data      │ │
└─────────────────┘            └─────────────────┘                 │ └─────────────┘ │
                                                                   │                 │
                                                                   │ ┌─────────────┐ │
                                                                   │ │ Background  │ │
                                                                   │ │ Services    │ │
                                                                   │ └─────────────┘ │
                                                                   └─────────────────┘
                                                                           │
                                                                           │ HTTP
                                                                   ┌───────▼───────┐
                                                                   │ Notification  │
                                                                   │ Services      │
                                                                   │               │
                                                                   │ ┌─────────────┐ │
                                                                   │ │ Telegram    │ │
                                                                   │ │ Bot         │ │
                                                                   │ └─────────────┘ │
                                                                   │                 │
                                                                   │ ┌─────────────┐ │
                                                                   │ │ Email       │ │
                                                                   │ │ Service     │ │
                                                                   │ └─────────────┘ │
                                                                   └─────────────────┘
```

## Component Architecture

### 1. Hardware Layer (ESP32)

#### Components:
- **ESP32 Microcontroller**: Main processing unit
- **DHT22 Sensor**: Temperature and humidity monitoring
- **SCD41 Sensor**: CO₂ concentration measurement
- **WiFi Module**: Network connectivity

#### Responsibilities:
- Sensor data collection every 5 minutes
- Data transmission to Firebase
- Manual refresh request handling
- Error handling and recovery
- WiFi connection management

#### Technical Specifications:
```cpp
// Key Configuration
- WiFi SSID: "ziq"
- Firebase Project: iot-co2-monitor
- Database URL: asia-southeast1.firebasedatabase.app
- Read Interval: 300,000ms (5 minutes)
- Check Interval: 5,000ms (5 seconds)
```

### 2. Cloud Backend (Firebase)

#### Components:
- **Firebase Realtime Database**: Real-time data storage
- **Firebase Authentication**: User management
- **Firebase Cloud Functions**: Serverless computing (planned)

#### Database Schema:
```json
{
  "sensor_data": {
    "timestamp": {
      "co2": 450,
      "temperature": 25.5,
      "humidity": 60.2,
      "source": "auto|manual"
    }
  },
  "refresh_requests": {
    "request_id": {
      "status": "pending|completed|failed",
      "timestamp": 1234567890,
      "error": "error_message"
    }
  },
  "users": {
    "user_id": {
      "email": "user@example.com",
      "role": "admin|user",
      "preferences": {}
    }
  }
}
```

### 3. Mobile Application (Flutter)

#### Architecture Pattern: Provider Pattern

#### Layers:

##### Presentation Layer
- **Pages**: Login, Home, History, Settings, Admin
- **Widgets**: Charts, Cards, Forms
- **Theme Provider**: Dark/Light mode management

##### Business Logic Layer
- **Services**: Authentication, Data, Notifications
- **Providers**: State management
- **Models**: Data structures

##### Data Layer
- **Firebase SDK**: Cloud communication
- **SharedPreferences**: Local storage
- **HTTP Client**: API calls

#### Key Features:
- Real-time data visualization
- Historical data analysis
- User authentication with role-based access
- Push notifications
- Offline capability
- Multi-platform support (Android, iOS, Web)

### 4. Notification Services

#### Components:
- **Telegram Bot**: Instant messaging alerts
- **Email Service**: Email notifications
- **Local Notifications**: In-app alerts

#### Notification Triggers:
- High CO₂ levels (>1000 ppm)
- Temperature extremes
- Humidity anomalies
- System errors

## Data Flow Architecture

### 1. Sensor Data Collection Flow
```
ESP32 → Sensors → Data Processing → Firebase → Mobile App → UI Update
```

### 2. Manual Refresh Flow
```
Mobile App → Firebase → ESP32 → Sensors → Data → Firebase → Mobile App
```

### 3. Notification Flow
```
Sensors → ESP32 → Firebase → Notification Service → User Device
```

### 4. Authentication Flow
```
User Input → Firebase Auth → Token Validation → App Access
```

## Security Architecture

### Authentication & Authorization
- **Firebase Authentication**: Email/password authentication
- **Role-based Access Control**: Admin and User roles
- **Token-based Sessions**: Secure API access
- **Credential Storage**: Encrypted local storage

### Data Security
- **HTTPS Communication**: Encrypted data transmission
- **Firebase Security Rules**: Database access control
- **Input Validation**: Client and server-side validation
- **Error Handling**: Secure error messages

## Scalability Considerations

### Horizontal Scaling
- **Firebase Auto-scaling**: Cloud infrastructure
- **Multiple ESP32 Devices**: Distributed sensor network
- **Load Balancing**: Firebase handles traffic distribution

### Performance Optimization
- **Data Caching**: Local storage for offline access
- **Efficient Queries**: Optimized Firebase queries
- **Background Processing**: Non-blocking operations
- **Image Optimization**: Compressed assets

## Deployment Architecture

### Development Environment
- **Flutter SDK**: 3.7.2+
- **Firebase CLI**: Cloud deployment
- **Arduino IDE**: ESP32 programming
- **Git Version Control**: Code management

### Production Environment
- **Firebase Hosting**: Web application
- **Google Play Store**: Android distribution
- **Apple App Store**: iOS distribution
- **ESP32 OTA Updates**: Over-the-air firmware updates

## Monitoring & Analytics

### System Monitoring
- **Firebase Analytics**: User behavior tracking
- **Error Reporting**: Crash and error monitoring
- **Performance Monitoring**: App performance metrics
- **Sensor Health**: Device status monitoring

### Data Analytics
- **Historical Trends**: Long-term data analysis
- **Alert Patterns**: Notification effectiveness
- **User Engagement**: Feature usage statistics
- **System Performance**: Response time metrics

## Future Enhancements

### Planned Features
- **Machine Learning**: Predictive analytics
- **IoT Gateway**: Multiple sensor support
- **Web Dashboard**: Administrative interface
- **API Integration**: Third-party services
- **Mobile OTA**: App updates

### Technical Improvements
- **Microservices**: Service decomposition
- **Containerization**: Docker deployment
- **CI/CD Pipeline**: Automated deployment
- **Database Optimization**: Query performance
- **Security Hardening**: Advanced security measures

## Technology Stack

### Frontend
- **Flutter**: 3.7.2+
- **Dart**: Programming language
- **Provider**: State management
- **fl_chart**: Data visualization

### Backend
- **Firebase**: Cloud platform
- **Firebase Realtime Database**: Data storage
- **Firebase Authentication**: User management
- **Firebase Cloud Functions**: Serverless computing

### Hardware
- **ESP32**: Microcontroller
- **DHT22**: Temperature/Humidity sensor
- **SCD41**: CO₂ sensor
- **WiFi Module**: Network connectivity

### Development Tools
- **Android Studio**: IDE
- **Arduino IDE**: Hardware programming
- **Firebase CLI**: Cloud management
- **Git**: Version control

## Conclusion

The SmartDash system architecture provides a robust, scalable, and secure foundation for environmental monitoring. The modular design allows for easy maintenance, feature additions, and system expansion. The use of modern technologies ensures reliability, performance, and user experience across multiple platforms. 