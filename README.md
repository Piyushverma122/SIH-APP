# Smart Tourist Safety App - Flutter Version

A comprehensive Flutter application designed to enhance tourist safety through real-time information, emergency services, and incident reporting capabilities.

## 🚀 Migration from React Native to Flutter

This app has been successfully migrated from React Native to Flutter, providing improved performance, better cross-platform consistency, and enhanced user experience.

### ✅ Migration Completed Features

- **Home Screen**: Interactive map with safety overlays, search functionality, and quick actions
- **Emergency Screen**: SOS button, emergency contacts, and quick action buttons
- **Incident Report Screen**: Comprehensive form for reporting safety incidents
- **Nearby Essentials Screen**: Location-based services discovery with filtering
- **Profile Screen**: User settings, emergency contacts management, and app information
- **Navigation**: Bottom tab navigation with Material Design icons

## 📱 Features

### 🏠 Home Dashboard
- Interactive crime and safety map
- Tabbed view for Crime Map, Natural Hazards, and Cultural Events
- Real-time location tracking
- Safety status indicator
- Quick access to emergency services

### 🆘 Emergency Services
- One-tap SOS activation
- Emergency contact quick dial
- Location sharing with emergency services
- Safety alerts and notifications

### 📋 Incident Reporting
- Detailed incident reporting forms
- Category-based incident classification
- Photo attachment capabilities
- Anonymous reporting option
- GPS location tagging

### 📍 Nearby Essentials
- Hospitals, police stations, and tourist services
- Real-time distance and direction information
- Service ratings and reviews
- Operating hours and contact information
- Filter by service type

### 👤 Profile & Settings
- Personal safety preferences
- Emergency contact management
- Language settings
- Privacy controls
- App information and support

## 🛠️ Technology Stack

### Flutter & Dart
- **Flutter 3.8+**: Cross-platform mobile development
- **Riverpod**: State management solution
- **Google Maps Flutter**: Interactive maps and location services

### Key Dependencies
```yaml
dependencies:
  flutter_riverpod: ^2.5.1      # State management
  google_maps_flutter: ^2.9.0   # Maps integration
  geolocator: ^13.0.1           # Location services
  geocoding: ^3.0.0             # Address geocoding
  http: ^1.2.2                  # API requests
  flutter_screenutil: ^5.9.3    # Responsive design
  lucide_icons: ^0.257.0        # Modern icon set
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.8.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / Xcode for platform-specific development

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd smart_tourist_app_flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Building for Release

**Android APK:**
```bash
flutter build apk --release
```

**iOS IPA:**
```bash
flutter build ios --release
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point and navigation
├── screens/                  # All application screens
│   ├── home_screen.dart
│   ├── emergency_screen.dart
│   ├── incident_report_screen.dart
│   ├── nearby_essentials_screen.dart
│   └── profile_screen.dart
├── widgets/                  # Reusable UI components
├── models/                   # Data models and classes
└── services/                 # API and business logic services
```

## 🔧 Configuration

### Permissions Configured

**Android** (`android/app/src/main/AndroidManifest.xml`):
- Location access (GPS and network-based)
- Internet connectivity
- Camera and storage access
- Phone call permissions

**iOS** (`ios/Runner/Info.plist`):
- Location access descriptions
- Camera usage description  
- Photo library access description

## 🎨 Design System

### Color Scheme
- **Primary**: `#007AFF` (iOS Blue)
- **Secondary**: `#8E8E93` (iOS Gray)  
- **Emergency**: Red variations for SOS features
- **Success**: Green for safety status
- **Warning**: Orange for alerts

## 📝 Migration Notes

### From React Native to Flutter

**Key Changes:**
1. **State Management**: React hooks → Riverpod
2. **Navigation**: React Navigation → Flutter TabBar
3. **Styling**: StyleSheet → Flutter Widgets  
4. **Maps**: react-native-maps → google_maps_flutter
5. **Location**: expo-location → geolocator

**Performance Improvements:**
- Faster startup with compiled Dart code
- Smoother animations and transitions
- Better memory management
- Consistent UI across platforms

## 🧪 Testing

Run tests using:
```bash
flutter test
```

Check code quality:
```bash
flutter analyze
```

## 📋 Current Status

✅ **Completed:**
- All 5 main screens migrated to Flutter
- Navigation system implemented
- Dependencies configured
- Platform permissions set up
- Project documentation

🔄 **Next Steps:**
- Google Maps API integration
- Real backend API connections  
- Push notifications setup
- Testing on physical devices
- App store deployment preparation

---

**Built with Flutter 💙 for enhanced tourist safety worldwide**
