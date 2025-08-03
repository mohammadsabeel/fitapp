# Firebase Setup Guide for HomeFit

## 🔥 Complete Firebase Configuration Steps

### 1. Create Firebase Project

1. Visit [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: `homefit-app`
4. Enable Google Analytics (recommended for user tracking)
5. Select or create Analytics account
6. Click **"Create project"**

### 2. Enable Authentication

1. In Firebase Console sidebar, click **Authentication**
2. Click **"Get started"**
3. Go to **"Sign-in method"** tab
4. Enable these providers:

#### Email/Password:
- Click on "Email/Password"
- Toggle **"Enable"**
- Click **"Save"**

#### Google Sign-In:
- Click on "Google"
- Toggle **"Enable"**  
- Select project support email
- Click **"Save"**

#### Facebook Login:
- Click on "Facebook"
- Toggle **"Enable"**
- Add your Facebook App ID and App Secret
- Click **"Save"**

### 3. Set Up Firestore Database

1. Click **Firestore Database** in sidebar
2. Click **"Create database"**
3. Choose **"Start in test mode"** (will configure rules later)
4. Select location closest to your users
5. Click **"Done"**

### 4. Enable Cloud Storage

1. Click **Storage** in sidebar
2. Click **"Get started"**
3. Select **"Start in test mode"**
4. Choose same location as Firestore
5. Click **"Done"**

### 5. Enable Cloud Messaging

1. Click **Cloud Messaging** in sidebar
2. No setup needed - enabled by default

### 6. Add Apps to Firebase Project

#### Android App Setup:

1. Click **"Add app"** → **Android** icon
2. **Package name:** `com.homefit.app`
3. **App nickname:** `HomeFit Android`
4. **Debug signing certificate:** (optional for now)
5. Click **"Register app"**
6. **Download** `google-services.json`
7. Place file in `android/app/` directory
8. Follow the configuration steps shown

#### iOS App Setup:

1. Click **"Add app"** → **iOS** icon  
2. **Bundle ID:** `com.homefit.app`
3. **App nickname:** `HomeFit iOS`
4. Click **"Register app"**
5. **Download** `GoogleService-Info.plist`
6. Add to Xcode project in `ios/Runner/`
7. Follow the configuration steps shown

#### Web App Setup:

1. Click **"Add app"** → **Web** icon
2. **App nickname:** `HomeFit Web`
3. Click **"Register app"**
4. Copy the Firebase config object
5. Update `lib/core/config/firebase_options.dart`

### 7. Configure Android Project

#### For Newer Flutter Projects (Kotlin DSL - `.kts` files):

Your project already has the correct structure! Just make these updates:

**Update `android/app/build.gradle.kts`:**
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")  // ✅ Already added
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.homefit.app.homefit"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.homefit.app.homefit"  // ✅ Already correct
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true  // Add this line
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // Firebase BoM - ✅ Already added
    implementation(platform("com.google.firebase:firebase-bom:34.0.0"))
    
    // Firebase services
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    implementation("com.google.firebase:firebase-storage")
    implementation("com.google.firebase:firebase-messaging")
    
    // Multidex support
    implementation("androidx.multidex:multidex:2.0.1")
}

flutter {
    source = "../.."
}
```

**Update `android/build.gradle.kts` (if it exists) or `android/settings.gradle`:**
```kotlin
// In android/settings.gradle - add this plugin management
pluginManagement {
    val flutterSdkPath = {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }()

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
```

#### For Older Flutter Projects (Groovy - `.gradle` files):

**Update `android/build.gradle`:**
```gradle
buildscript {
    ext.kotlin_version = '1.7.10'
    dependencies {
        classpath 'com.android.tools.build:gradle:7.3.0'
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
        classpath 'com.google.gms:google-services:4.4.0'  // Add this line
    }
}
```

**Update `android/app/build.gradle`:**
```gradle
apply plugin: 'com.android.application'
apply plugin: 'kotlin-android'
apply from: "$flutterRoot/packages/flutter_tools/gradle/flutter.gradle"
apply plugin: 'com.google.gms.google-services'  // Add this line

android {
    compileSdkVersion 34
    ndkVersion flutter.ndkVersion

    defaultConfig {
        applicationId "com.homefit.app"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode flutterVersionCode.toInteger()
        versionName flutterVersionName
        multiDexEnabled true  // Add this line
    }
}

dependencies {
    implementation "org.jetbrains.kotlin:kotlin-stdlib-jdk7:$kotlin_version"
    implementation 'androidx.multidex:multidex:2.0.1'  // Updated version
}
```

### 8. Configure iOS Project

#### Update `ios/Podfile`:
```ruby
platform :ios, '12.0'

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end
```

#### In Xcode:
1. Open `ios/Runner.xcworkspace`
2. Drag `GoogleService-Info.plist` into the Runner target
3. Ensure it's added to the Runner target
4. Build settings → iOS Deployment Target → 12.0

### 9. Update Firebase Configuration File

Replace placeholder values in `lib/core/config/firebase_options.dart` with actual values from Firebase Console:

```dart
// Get these values from:
// Firebase Console → Project Settings → General → Your apps

static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSyBjfN9KEiybrXzGVlQP_-Y57wZ8NIeN3kI',
  appId: '1:13577173467:android:6adb29855a4979f72c4ffe',
  messagingSenderId: '13577173467',
  projectId: 'homefit-app-95164',
  authDomain: 'homefit-app-95164.firebaseapp.com',
  storageBucket: 'homefit-app-95164.appspot.com',
  measurementId: 'your-measurement-id',
);

static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyBjfN9KEiybrXzGVlQP_-Y57wZ8NIeN3kI',
  appId: '1:13577173467:android:6adb29855a4979f72c4ffe',
  messagingSenderId: '13577173467',
  projectId: 'homefit-app-95164',
  storageBucket: 'homefit-app-95164.appspot.com',
);

static const FirebaseOptions ios = FirebaseOptions(
  apiKey: 'your-ios-api-key',
  appId: 'your-ios-app-id',
  messagingSenderId: 'your-sender-id',
  projectId: 'your-project-id',
  storageBucket: 'your-project-id.appspot.com',
  iosBundleId: 'com.homefit.app',
);
```

### 10. Set Up Security Rules

#### Firestore Security Rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow users to read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Workouts - readable by all, writable by trainers/admins
    match /workouts/{workoutId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (getUserRole() == 'admin' || getUserRole() == 'trainer');
    }
    
    // Messages between users
    match /messages/{messageId} {
      allow read, write: if request.auth != null && 
        (resource.data.senderId == request.auth.uid || 
         resource.data.receiverId == request.auth.uid);
    }
    
    // Progress tracking - user's own data only
    match /progress/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Admin only collections
    match /admin/{document=**} {
      allow read, write: if request.auth != null && getUserRole() == 'admin';
    }
    
    // Helper function to get user role
    function getUserRole() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
    }
  }
}
```

#### Storage Security Rules:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures - users can manage their own
    match /profile_pictures/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Workout content - trainers and admins can upload
    match /workout_content/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (getUserRole() == 'admin' || getUserRole() == 'trainer');
    }
    
    // App content - admin only
    match /app_content/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && getUserRole() == 'admin';
    }
    
    function getUserRole() {
      return firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role;
    }
  }
}
```

### 11. Test Firebase Connection

Run this command to test your setup:

```bash
flutter run
```

### 12. Enable Required Google Cloud APIs

In Google Cloud Console (console.cloud.google.com):

1. Select your Firebase project
2. Go to **APIs & Services** → **Library**
3. Enable these APIs:
   - Firebase Authentication API
   - Cloud Firestore API
   - Firebase Storage API
   - Firebase Cloud Messaging API
   - Identity and Access Management (IAM) API

### 13. Social Login Setup

#### Google Sign-In:
1. Go to Google Cloud Console → **APIs & Services** → **Credentials**
2. Create OAuth 2.0 Client IDs for:
   - **Android:** Use SHA-1 fingerprint from your keystore
   - **iOS:** Use your bundle identifier
   - **Web:** Add authorized origins

#### Facebook Login:
1. Create app at [developers.facebook.com](https://developers.facebook.com)
2. Add **Facebook Login** product
3. Configure OAuth redirect URIs:
   - `https://your-project-id.firebaseapp.com/__/auth/handler`
4. Add App ID and Secret to Firebase Authentication

### 14. Production Setup

#### For Production Release:

1. **Generate release keystore** (Android):
```bash
keytool -genkey -v -keystore ~/homefit-release-key.keystore -keyalg RSA -keysize 2048 -validity 10000 -alias homefit
```

2. **Update security rules** to production mode
3. **Enable App Check** for security
4. **Set up Firebase Performance Monitoring**
5. **Configure Crashlytics**

### 15. Verification Steps

1. ✅ Authentication works (email/password, Google, Facebook)
2. ✅ Firestore read/write operations work
3. ✅ File uploads to Storage work
4. ✅ Push notifications work
5. ✅ Security rules are properly configured

### 🚨 Important Notes

- **Never commit** `google-services.json` or `GoogleService-Info.plist` to public repositories
- Use **different Firebase projects** for development, staging, and production
- **Test security rules** thoroughly before going live
- **Monitor usage** and billing in Firebase Console
- **Enable App Check** for production to prevent abuse

### 🔧 Troubleshooting

**Common Issues:**

1. **Build errors:** Ensure all configuration files are in correct locations
2. **Authentication not working:** Check package names and bundle IDs match exactly
3. **Permission denied:** Review Firestore security rules
4. **Social login fails:** Verify OAuth configuration in respective platforms

### 📱 Testing

Test your setup with these scenarios:
- Register new users with different roles
- Login with email/password and social providers
- Upload profile pictures
- Send messages between users
- Create and view workout content

---

**Your HomeFit Firebase backend is now ready! 🚀**
