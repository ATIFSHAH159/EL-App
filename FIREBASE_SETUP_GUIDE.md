# Firebase Cloud Messaging Setup Guide for Elderlyze App

## Issues Fixed

✅ **Service Worker Error**: Fixed the Firebase service worker registration issue by adding proper error handling and web configuration.

✅ **FCM Service**: Updated FCM service with better error handling and platform-specific initialization.

✅ **Signup Error**: Fixed the signup screen FCM error by adding try-catch blocks around FCM token retrieval.

## Firebase Console Configuration

### 1. Firebase Project Setup

1. **Go to [Firebase Console](https://console.firebase.google.com/)**
2. **Create a new project** or select existing project
3. **Enable the following services:**
   - Authentication (Email/Password)
   - Firestore Database
   - Cloud Messaging
   - Cloud Functions

### 2. Authentication Setup

1. **Go to Authentication > Sign-in method**
2. **Enable Email/Password authentication**
3. **Configure authorized domains** (add your domain if deploying web)

### 3. Firestore Database Setup

1. **Go to Firestore Database**
2. **Create database in production mode**
3. **Set up security rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can read/write their own medicines
    match /users/{userId}/medicines/{medicineId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 4. Cloud Messaging Setup

1. **Go to Cloud Messaging**
2. **Generate Server Key** (if not already generated)
3. **Configure Web Push Certificates** (for web notifications)

### 5. Cloud Functions Setup

1. **Install Firebase CLI:**
   ```bash
   npm install -g firebase-tools
   ```

2. **Login to Firebase:**
   ```bash
   firebase login
   ```

3. **Initialize Firebase in your project:**
   ```bash
   firebase init functions
   ```

4. **Deploy Cloud Functions:**
   ```bash
   firebase deploy --only functions
   ```

## Android Configuration

### 1. Add Firebase to Android App

1. **Download `google-services.json`** from Firebase Console
2. **Place it in `android/app/` directory**

### 2. Update Android Dependencies

**File: `android/app/build.gradle`**
```gradle
dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-messaging'
    implementation 'com.google.firebase:firebase-analytics'
}
```

### 3. Update Android Manifest

**File: `android/app/src/main/AndroidManifest.xml`**
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />

<application>
    <!-- Firebase Cloud Messaging Service -->
    <service
        android:name="io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService"
        android:exported="false">
        <intent-filter>
            <action android:name="com.google.firebase.MESSAGING_EVENT" />
        </intent-filter>
    </service>
    
    <!-- Notification Channel -->
    <meta-data
        android:name="com.google.firebase.messaging.default_notification_channel_id"
        android:value="medicine_reminders" />
</application>
```

## iOS Configuration

### 1. Add Firebase to iOS App

1. **Download `GoogleService-Info.plist`** from Firebase Console
2. **Add it to `ios/Runner/` directory in Xcode**

### 2. Update iOS Dependencies

**File: `ios/Podfile`**
```ruby
pod 'Firebase/Messaging'
```

### 3. Update iOS Capabilities

1. **Open `ios/Runner.xcworkspace` in Xcode**
2. **Enable Push Notifications capability**
3. **Add Background Modes:**
   - Background fetch
   - Remote notifications

## Web Configuration

### 1. Firebase Web Config

**File: `web/firebase-config.js`** (create this file)
```javascript
// Firebase configuration for web
const firebaseConfig = {
  apiKey: "your-api-key",
  authDomain: "your-project.firebaseapp.com",
  projectId: "your-project-id",
  storageBucket: "your-project.appspot.com",
  messagingSenderId: "123456789",
  appId: "your-app-id"
};

// Initialize Firebase
firebase.initializeApp(firebaseConfig);
```

### 2. Update Service Worker

The `web/firebase-messaging-sw.js` file has been created with proper configuration.

## Testing Notifications

### 1. Test from Firebase Console

1. **Go to Cloud Messaging > Send your first message**
2. **Create notification:**
   - Title: "Test Notification"
   - Body: "This is a test from Firebase Console"
3. **Select your app**
4. **Send notification**

### 2. Test from Cloud Functions

Use the test function in your Cloud Functions:

```javascript
// Call this function from your app
const result = await FirebaseFunctions.instance
  .httpsCallable('sendTestNotification')
  .call();
```

## Troubleshooting

### Common Issues:

1. **Service Worker Error**: Make sure `firebase-messaging-sw.js` is in the `web/` directory
2. **Permission Denied**: Check Firestore security rules
3. **Token Issues**: Ensure FCM is properly initialized before getting tokens
4. **Background Notifications**: Test on physical device, not simulator

### Debug Steps:

1. **Check console logs** for FCM token and permission status
2. **Verify Firebase project configuration**
3. **Test on physical device** (notifications don't work in simulator)
4. **Check notification permissions** in device settings

## Security Best Practices

1. **Use Firestore security rules** to protect user data
2. **Validate FCM tokens** before sending notifications
3. **Implement rate limiting** for notification sending
4. **Use HTTPS** for all web communications
5. **Regularly update** Firebase SDK versions

## Next Steps

1. **Deploy your Cloud Functions**
2. **Test notifications on physical device**
3. **Configure notification scheduling**
4. **Set up analytics** for notification engagement
5. **Implement notification preferences** in your app

## Support

If you encounter issues:
1. Check Firebase Console logs
2. Verify all configuration files are in place
3. Test on physical device
4. Check network connectivity
5. Verify Firebase project settings
