# HomeFit - Complete Fitness Training Platform

## 🏋️‍♀️ Overview

HomeFit is a comprehensive Flutter-based fitness training platform with Firebase backend that supports three user roles:

- **Trainees**: Access workouts, track progress, and communicate with trainers
- **Trainers**: Manage clients, create content, and provide guidance  
- **Admins**: Manage the entire platform, users, and content

## 🚀 Features

### 🔐 Authentication & Account Management
- Role-based registration (Trainee/Trainer/Admin)
- Secure login with Firebase Authentication
- Social login (Google, Facebook)
- Password reset functionality
- Profile management with role-specific data

### 👥 User Features (Trainees)
- Motivational home screen with wellness imagery
- Browse, search, and filter workout library
- Video guides with step-by-step instructions
- Custom workout routine creation
- Daily check-ins (workouts, mood, energy)
- Progress tracking with visual charts and badges
- Motivational reminders and group challenges
- Educational resources (articles, tips, quizzes)
- Direct communication with assigned trainers

### 🏃‍♂️ Trainer Features
- Dashboard with assigned users
- User progress and mood monitoring
- Direct feedback and encouragement system
- Personalized routine suggestions
- In-app messaging with trainees
- Challenge participation monitoring
- Collaboration with admins on content

### 🛠️ Admin Features
- Content management (workouts, videos, articles)
- User and trainer account oversight
- Motivational content curation
- Community challenge moderation
- Analytics dashboards
- System-wide announcements
- Content approval workflows

### 🔧 System Features
- Responsive design for all devices
- Offline capability for core features
- Firebase security with role-based permissions
- Push notifications and reminders
- Real-time messaging
- Progress analytics
- Content recommendations

## 🛠️ Firebase Setup Instructions

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project"
3. Enter project name: `homefit-app` (or your preferred name)
4. Enable Google Analytics (recommended)
5. Select your Analytics account
6. Click "Create project"

### Step 2: Configure Firebase Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get started**
3. Go to **Sign-in method** tab
4. Enable the following providers:
   - **Email/Password**: Click and enable
   - **Google**: Click, enable, and add your project's OAuth 2.0 client IDs
   - **Facebook**: Click, enable, and add your Facebook App ID and secret

### Step 3: Set Up Cloud Firestore

1. Go to **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (we'll configure security rules later)
4. Select your preferred location
5. Click **Done**

### Step 4: Configure Firebase Storage

1. Go to **Storage**
2. Click **Get started**
3. Start in test mode
4. Choose your storage location
5. Click **Done**

### Step 5: Enable Firebase Cloud Messaging

1. Go to **Cloud Messaging**
2. No additional setup required - it's enabled by default

### Step 6: Add Flutter App to Firebase Project

#### For Android:
1. Click **Add app** and select Android
2. Enter package name: `com.homefit.app`
3. Enter app nickname: `HomeFit Android`
4. Download `google-services.json`
5. Place it in `android/app/`

#### For iOS:
1. Click **Add app** and select iOS
2. Enter bundle ID: `com.homefit.app`
3. Enter app nickname: `HomeFit iOS`
4. Download `GoogleService-Info.plist`
5. Place it in `ios/Runner/`

### Step 7: Configure Android

1. Open `android/build.gradle` and add:
\`\`\`gradle
buildscript {
    dependencies {
        // ... existing dependencies
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
\`\`\`

2. Open `android/app/build.gradle` and add at the bottom:
\`\`\`gradle
apply plugin: 'com.google.gms.google-services'
\`\`\`

3. Also in `android/app/build.gradle`, ensure minimum SDK version:
\`\`\`gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
\`\`\`

### Step 8: Configure iOS

1. Open `ios/Runner.xcworkspace` in Xcode
2. Drag `GoogleService-Info.plist` into the Runner target
3. Ensure minimum iOS version in `ios/Podfile`:
\`\`\`ruby
platform :ios, '12.0'
\`\`\`

### Step 9: Update Firebase Configuration

1. Open `lib/core/config/firebase_options.dart`
2. Replace placeholder values with your actual Firebase configuration:
   - Get these values from Firebase Console → Project settings → General tab
   - Each platform (Web, Android, iOS) has different configuration values

### Step 10: Set Up Firestore Security Rules

Replace the default rules in Firestore with:

\`\`\`javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Workouts can be read by authenticated users
    match /workouts/{workoutId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (resource.data.createdBy == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Messages between users
    match /messages/{messageId} {
      allow read, write: if request.auth != null && 
        (resource.data.senderId == request.auth.uid || 
         resource.data.receiverId == request.auth.uid);
    }
    
    // Progress tracking
    match /progress/{progressId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Admin-only collections
    match /analytics/{document=**} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
\`\`\`

### Step 11: Configure Storage Security Rules

\`\`\`javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile pictures
    match /profile_pictures/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Workout videos and images
    match /workout_content/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'trainer']);
    }
    
    // General app content
    match /app_content/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
\`\`\`

## 📱 Installation & Running

### Prerequisites
- Flutter SDK (latest stable version)
- Android Studio / Xcode for mobile development
- Firebase CLI (optional, for deployment)

### Installation Steps

1. **Install dependencies:**
\`\`\`bash
flutter pub get
\`\`\`

2. **Configure Firebase (follow steps above)**

3. **Run the app:**
\`\`\`bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For web
flutter run -d chrome
\`\`\`

## 🏗️ Project Structure

\`\`\`
lib/
├── core/
│   ├── config/           # Firebase configuration
│   ├── router/           # App navigation
│   ├── theme/            # App theming
│   └── services/         # Core services (notifications, etc.)
├── features/
│   ├── auth/             # Authentication
│   │   ├── models/       # User models
│   │   └── presentation/ # Login, register, etc.
│   ├── home/             # Home dashboard
│   ├── workouts/         # Workout library & details
│   ├── progress/         # Progress tracking
│   ├── messaging/        # In-app messaging
│   ├── profile/          # User profiles
│   ├── trainer/          # Trainer-specific features
│   ├── admin/            # Admin panel
│   └── onboarding/       # First-time user setup
└── main.dart             # App entry point
\`\`\`

---

**Happy Coding! 🚀**
