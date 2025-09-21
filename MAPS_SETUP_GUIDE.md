# Google Maps Setup Guide for Smart Tourist App

# Maps Setup Guide for Smart Tourist App

⚠️ **UPDATE**: This app now uses **Leaflet/OpenStreetMap** instead of Google Maps for better compatibility and no API key requirements!

## Current Implementation: Leaflet Maps

The app now uses `flutter_map` package with OpenStreetMap tiles, which provides:
- No API key requirements
- Free usage without limitations  
- Customizable markers and popups
- Better cross-platform compatibility

## Previous Google Maps Setup (Legacy)

*The information below is kept for reference, but Google Maps is no longer used in this app.*

This Flutter app previously used Google Maps to display location-based information for tourists. Follow these steps if you want to revert to Google Maps integration.

## Prerequisites

1. Google Cloud Platform account
2. Valid payment method (Google Maps API requires billing enabled)
3. Flutter development environment set up

## Step 1: Create Google Cloud Project

1. Go to the [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Note your Project ID

## Step 2: Enable Required APIs

Enable the following APIs in the Google Cloud Console:

1. **Maps SDK for Android**
   - Go to APIs & Services > Library
   - Search for "Maps SDK for Android"
   - Click Enable

2. **Maps SDK for iOS** 
   - Search for "Maps SDK for iOS"
   - Click Enable

3. **Geocoding API**
   - Search for "Geocoding API"
   - Click Enable

4. **Places API** (Optional, for enhanced location search)
   - Search for "Places API"
   - Click Enable

## Step 3: Create API Keys

1. Go to APIs & Services > Credentials
2. Click "Create Credentials" > "API Key"
3. Copy the generated API key
4. **Important**: Restrict the API key for security

### API Key Restrictions

For production apps, restrict your API keys:

**Android Key:**
- Application restrictions: Android apps
- Add your app's package name and SHA-1 certificate fingerprint

**iOS Key:**
- Application restrictions: iOS apps  
- Add your app's bundle identifier

**API Restrictions:**
- Restrict to only the APIs you need (Maps SDK, Geocoding, etc.)

## Step 4: Configure Android

### Add API Key to AndroidManifest.xml

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<application
    android:label="smart_tourist_app_flutter"
    android:name="${applicationName}"
    android:icon="@mipmap/ic_launcher">
    
    <!-- Add this meta-data for Google Maps API key -->
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_ANDROID_API_KEY_HERE"/>
    
    <activity
        android:name=".MainActivity"
        android:exported="true"
        ...>
```

### Get SHA-1 Certificate Fingerprint

**For Debug (Development):**
```bash
keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore
```
Default password: `android`

**For Release:**
```bash
keytool -list -v -alias YOUR_ALIAS -keystore YOUR_KEYSTORE_FILE
```

## Step 5: Configure iOS

### Add API Key to AppDelegate

Edit `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps  // Add this import

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Add this line with your iOS API key
    GMSServices.provideAPIKey("YOUR_IOS_API_KEY_HERE")
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### Update iOS Podfile

Edit `ios/Podfile` to set minimum deployment target:

```ruby
platform :ios, '11.0'  # Minimum for Google Maps

# Add this if not present
use_frameworks!

target 'Runner' do
  use_frameworks!
  use_modular_headers!
  
  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end
```

## Step 6: Update Dependencies

Ensure your `pubspec.yaml` has the correct Google Maps dependency:

```yaml
dependencies:
  google_maps_flutter: ^2.9.0
  geolocator: ^13.0.1
  geocoding: ^3.0.0
```

## Step 7: Test the Integration

1. Run `flutter pub get`
2. For iOS: `cd ios && pod install && cd ..`
3. Run your app: `flutter run`

### Test Checklist

- [ ] Map displays correctly on both Android and iOS
- [ ] Current location marker appears
- [ ] Map gestures work (pinch, zoom, pan)
- [ ] No API key errors in console logs
- [ ] Geocoding works for address search

## Step 8: Production Considerations

### Security Best Practices

1. **Never commit API keys to version control**
   - Use environment variables or build-time configurations
   - Add API keys to `.gitignore`

2. **Implement API key restrictions**
   - Bundle ID restrictions for iOS
   - Package name + SHA-1 restrictions for Android
   - API restrictions to limit usage

3. **Monitor API usage**
   - Set up billing alerts in Google Cloud
   - Monitor daily usage in the console

### Environment Variables Setup

Create separate API keys for development and production:

**Development:**
- Unrestricted or loosely restricted for testing
- Different project or separate keys

**Production:**
- Fully restricted by app signatures
- Monitor usage and set quotas

## Troubleshooting

### Common Issues

1. **"API Key not found" errors**
   - Check if API key is correctly added to AndroidManifest.xml/AppDelegate
   - Verify the API key hasn't been restricted too aggressively

2. **Maps not loading**
   - Ensure the Maps SDK is enabled in Google Cloud
   - Check if billing is enabled for your project
   - Verify network connectivity and permissions

3. **iOS build errors**
   - Run `pod install` in the ios directory
   - Check minimum iOS deployment target (11.0+)
   - Clean and rebuild: `flutter clean && flutter pub get`

4. **Location not working**
   - Check location permissions in app settings
   - Verify location permissions are requested in code
   - Test on physical device (location doesn't work in simulator)

### Debug Commands

```bash
# Check Flutter configuration
flutter doctor

# Clean project
flutter clean
flutter pub get

# iOS specific
cd ios && pod install && cd ..

# Android specific - check debug keystore
keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore
```

## Cost Management

### Free Tier Limits

Google Maps provides monthly free usage:
- **Maps SDK**: $200 monthly credit (28,500 map loads)
- **Geocoding API**: 40,000 requests per month
- **Places API**: Various limits per API type

### Optimization Tips

1. **Cache map data** when possible
2. **Limit map updates** to reduce API calls  
3. **Use static maps** for non-interactive displays
4. **Implement proper error handling** for quota limits

## Support Resources

- [Google Maps Platform Documentation](https://developers.google.com/maps)
- [Flutter Google Maps Plugin](https://pub.dev/packages/google_maps_flutter)
- [Google Cloud Support](https://cloud.google.com/support)

---

For additional help with the Smart Tourist App setup, create an issue in the project repository.