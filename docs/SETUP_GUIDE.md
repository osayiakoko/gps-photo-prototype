# Setup Guide

This guide provides step-by-step instructions for setting up the GPS Photo Capture application on Android and iOS devices.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Initial Setup](#initial-setup)
- [Android Configuration](#android-configuration)
- [iOS Configuration](#ios-configuration)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)

---

## Prerequisites

Before you begin, ensure you have the following installed:

### Required Software

1. **Flutter SDK** (3.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter --version`

2. **Dart SDK** (3.0 or higher)
   - Included with Flutter SDK
   - Verify installation: `dart --version`

3. **Android Studio** (for Android development)
   - Download from: https://developer.android.com/studio
   - Install Android SDK (API level 21 or higher)
   - Install Android Emulator (optional, for testing)

4. **Xcode** (for iOS development, macOS only)
   - Download from Mac App Store
   - Version 12.0 or higher
   - Install iOS Simulator (optional, for testing)

5. **Git**
   - Download from: https://git-scm.com/downloads
   - Verify installation: `git --version`

### Device Requirements

- **Android**: Device running Android 5.0 (API 21) or higher with camera and GPS
- **iOS**: Device running iOS 12.0 or higher with camera and GPS

---

## Initial Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd gps_photo_prototype
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

This will install all required packages:
- camera
- geolocator
- geocoding
- image
- permission_handler
- path_provider
- connectivity_plus

### 3. Verify Flutter Installation

```bash
flutter doctor
```

Ensure all checks pass. If there are issues, follow the recommendations provided by `flutter doctor`.

---

## Android Configuration

### Step 1: Configure AndroidManifest.xml

Open `android/app/src/main/AndroidManifest.xml` and add the following permissions:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Required Permissions -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.INTERNET" />
    
    <!-- Storage permission for Android 12 and below -->
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />
    
    <!-- Camera features -->
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
    
    <application
        android:label="GPS Photo Capture"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
</manifest>
```

### Step 2: Configure build.gradle

Open `android/app/build.gradle` and ensure the following settings:

```gradle
android {
    namespace "com.example.gps_photo_prototype"
    compileSdkVersion 34
    ndkVersion flutter.ndkVersion

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = '1.8'
    }

    defaultConfig {
        applicationId "com.example.gps_photo_prototype"
        minSdkVersion 21  // Android 5.0 Lollipop
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
        }
    }
}
```

### Step 3: Configure Gradle Properties

Open `android/gradle.properties` and ensure:

```properties
org.gradle.jvmargs=-Xmx4G
android.useAndroidX=true
android.enableJetifier=true
```

### Step 4: Build and Run on Android

```bash
# Connect Android device or start emulator
flutter devices

# Run the app
flutter run
```

---

## iOS Configuration

### Step 1: Configure Info.plist

Open `ios/Runner/Info.plist` and add the following permission descriptions:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Existing keys... -->
    
    <!-- Camera Permission -->
    <key>NSCameraUsageDescription</key>
    <string>This app requires camera access to capture photos of customers and stores with embedded location information.</string>
    
    <!-- Location Permission -->
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>This app requires location access to embed GPS coordinates and address information on captured photos.</string>
    
    <!-- Photo Library Permission -->
    <key>NSPhotoLibraryUsageDescription</key>
    <string>This app requires photo library access to save captured photos with embedded location information.</string>
    
    <!-- Photo Library Add Permission (iOS 11+) -->
    <key>NSPhotoLibraryAddUsageDescription</key>
    <string>This app requires permission to save photos with embedded location information to your photo library.</string>
    
    <!-- Other existing keys... -->
</dict>
</plist>
```

### Step 2: Configure Podfile

Open `ios/Podfile` and ensure the following:

```ruby
# Uncomment this line to define a global platform for your project
platform :ios, '12.0'

# CocoaPods analytics sends network stats synchronously affecting flutter build latency.
ENV['COCOAPODS_DISABLE_STATS'] = 'true'

project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'), __FILE__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. If you're running pod install manually, make sure flutter pub get is executed first"
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try deleting Generated.xcconfig, then run flutter pub get"
end

require File.expand_path(File.join('packages', 'flutter_tools', 'bin', 'podhelper'), flutter_root)

flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
  
  target 'RunnerTests' do
    inherit! :search_paths
  end
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    end
  end
end
```

### Step 3: Install CocoaPods Dependencies

```bash
cd ios
pod install
cd ..
```

### Step 4: Build and Run on iOS

```bash
# Connect iOS device or start simulator
flutter devices

# Run the app
flutter run
```

---

## Testing

### Run Unit Tests

```bash
flutter test
```

### Run Integration Tests

```bash
flutter test test/integration/
```

### Run Property-Based Tests

```bash
flutter test test/property_tests/
```

### Run Tests with Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html  # macOS
# or
xdg-open coverage/html/index.html  # Linux
```

### Test on Real Devices

For best results, test on real devices with actual GPS and camera hardware:

**Android:**
```bash
# Enable USB debugging on device
# Connect device via USB
flutter run --release
```

**iOS:**
```bash
# Connect device via USB
# Trust the computer on device
flutter run --release
```

---

## Troubleshooting

### Common Issues

#### 1. Flutter Doctor Issues

**Problem:** `flutter doctor` shows errors

**Solution:**
```bash
# Update Flutter
flutter upgrade

# Clear cache
flutter clean
flutter pub get

# Run doctor again
flutter doctor -v
```

#### 2. Android Build Fails

**Problem:** Gradle build errors

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

#### 3. iOS Build Fails

**Problem:** CocoaPods or Xcode errors

**Solution:**
```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter clean
flutter pub get
flutter run
```

#### 4. Permission Errors on Android

**Problem:** Permissions not working

**Solution:**
- Verify AndroidManifest.xml has all required permissions
- Uninstall and reinstall the app
- Check device settings → Apps → GPS Photo Capture → Permissions
- Ensure minSdkVersion is 21 or higher

#### 5. Permission Errors on iOS

**Problem:** Permissions not working

**Solution:**
- Verify Info.plist has all usage descriptions
- Uninstall and reinstall the app
- Check device Settings → Privacy → Camera/Location
- Ensure deployment target is iOS 12.0 or higher

#### 6. Camera Not Working

**Problem:** Camera fails to initialize

**Solution:**
- Close other apps using the camera
- Restart the device
- Check camera permissions in device settings
- Verify camera hardware is functional
- Check for camera plugin conflicts

#### 7. Location Not Available

**Problem:** GPS coordinates not retrieved

**Solution:**
- Enable location services in device settings
- Grant location permissions to the app
- Move to an area with clear sky view
- Wait longer for GPS fix (can take 30+ seconds initially)
- Check for location plugin conflicts

#### 8. Address Lookup Fails

**Problem:** Address shows as "unavailable"

**Solution:**
- Check internet connectivity
- Verify INTERNET permission is granted (Android)
- Try again in a different location
- Address lookup may not work in remote areas
- App will fall back to GPS coordinates only

#### 9. Photos Not Saving

**Problem:** Save operation fails

**Solution:**
- Check available storage space
- Verify storage permissions (Android)
- Check app has write access to storage
- Try clearing app cache
- Restart the app

#### 10. Build Errors After Dependency Update

**Problem:** Errors after running `flutter pub get`

**Solution:**
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter run
```

### Getting Help

If you encounter issues not covered here:

1. Check the [Flutter documentation](https://flutter.dev/docs)
2. Search [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)
3. Review plugin documentation:
   - [camera](https://pub.dev/packages/camera)
   - [geolocator](https://pub.dev/packages/geolocator)
   - [geocoding](https://pub.dev/packages/geocoding)
   - [permission_handler](https://pub.dev/packages/permission_handler)
4. Check GitHub issues for the specific plugin
5. Contact the development team

---

## Next Steps

After successful setup:

1. Review the [API Documentation](API_DOCUMENTATION.md)
2. Read the [README](../README.md) for usage instructions
3. Explore the codebase structure
4. Run the test suite to verify everything works
5. Try capturing a photo with location embedding

---

## Platform-Specific Notes

### Android

- **Minimum SDK:** API 21 (Android 5.0 Lollipop)
- **Target SDK:** API 34 (Android 14)
- **Storage:** Uses scoped storage on Android 10+
- **Permissions:** Runtime permissions required for camera and location
- **GPS:** May take longer to acquire initial fix

### iOS

- **Minimum Version:** iOS 12.0
- **Target Version:** iOS 17.0
- **Storage:** Uses app documents directory
- **Permissions:** Must provide usage descriptions in Info.plist
- **GPS:** Generally faster GPS acquisition than Android

---

## Development Environment Setup

### Recommended IDE Setup

**Visual Studio Code:**
```bash
# Install Flutter extension
code --install-extension Dart-Code.flutter
code --install-extension Dart-Code.dart-code
```

**Android Studio:**
- Install Flutter plugin
- Install Dart plugin
- Configure Flutter SDK path

### Useful Commands

```bash
# Check Flutter version
flutter --version

# List connected devices
flutter devices

# Run in debug mode
flutter run

# Run in release mode
flutter run --release

# Build APK (Android)
flutter build apk

# Build IPA (iOS)
flutter build ios

# Analyze code
flutter analyze

# Format code
flutter format .

# Clean build artifacts
flutter clean
```

---

## Production Deployment

### Android

1. **Generate signing key:**
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. **Configure signing in `android/app/build.gradle`**

3. **Build release APK:**
```bash
flutter build apk --release
```

4. **Build App Bundle:**
```bash
flutter build appbundle --release
```

### iOS

1. **Configure signing in Xcode**
2. **Build release IPA:**
```bash
flutter build ios --release
```

3. **Archive and upload via Xcode**

---

## Maintenance

### Updating Dependencies

```bash
# Check for outdated packages
flutter pub outdated

# Update packages
flutter pub upgrade

# Update Flutter SDK
flutter upgrade
```

### Version Management

Update version in `pubspec.yaml`:
```yaml
version: 1.0.0+1
```

Format: `major.minor.patch+build`

---

## Support

For technical support or questions:
- Email: [Add support email]
- Documentation: [Add docs URL]
- Issue Tracker: [Add GitHub issues URL]
