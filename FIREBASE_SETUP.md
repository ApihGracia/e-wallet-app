# Firebase Setup Guide

## Step 1: Create Firebase Project

1. Visit [Firebase Console](https://console.firebase.google.com/)
2. Click **Add project**
3. Name it: `e-wallet-app`
4. Disable Google Analytics (optional for this project)
5. Click **Create project**

## Step 2: Enable Authentication

1. In Firebase Console, select your project
2. Go to **Build** > **Authentication**
3. Click **Get started**
4. Click on **Email/Password** tab
5. Enable **Email/Password** sign-in method
6. Click **Save**

## Step 3: Create Firestore Database

1. Go to **Build** > **Firestore Database**
2. Click **Create database**
3. Select **Start in test mode** (for development)
4. Choose your preferred location (e.g., us-central)
5. Click **Enable**

## Step 4: Configure Firestore Security Rules

1. Go to **Firestore Database** > **Rules** tab
2. Replace the default rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
    }
    
    // Transactions collection
    match /transactions/{transactionId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
    }
    
    // Budgets collection
    match /budgets/{budgetId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create, update: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
    }
  }
}
```

3. Click **Publish**

## Step 5: Add Firebase to Android App

### 5.1: Register Android App

1. In Firebase Console, click the Android icon (or gear icon > Project settings)
2. Click **Add app** > **Android**
3. Enter your package name: `com.example.e_wallet_app`
   - Find it in `android/app/build.gradle.kts` under `applicationId`
4. Enter app nickname (optional): `E-Wallet App`
5. Click **Register app**

### 5.2: Download Configuration File

1. Download `google-services.json`
2. Place it in: `android/app/google-services.json`

### 5.3: Add Firebase SDK

1. Open `android/build.gradle.kts`
2. Add Google services classpath to buildscript dependencies:

```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}
```

3. Open `android/app/build.gradle.kts`
4. Add the plugin at the bottom:

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Add this line
}
```

## Step 6: Add Firebase to iOS App (Optional)

### 6.1: Register iOS App

1. In Firebase Console, click the iOS icon
2. Enter your bundle ID (found in `ios/Runner/Info.plist`)
3. Click **Register app**

### 6.2: Download Configuration File

1. Download `GoogleService-Info.plist`
2. Open `ios/Runner.xcworkspace` in Xcode
3. Drag `GoogleService-Info.plist` into the Runner folder
4. Make sure "Copy items if needed" is checked

## Step 7: Verify Setup

### Run Flutter Pub Get

```bash
flutter pub get
```

### Test the Configuration

1. Start your app:
   ```bash
   flutter run
   ```

2. Try to register a new user
3. Check Firebase Console > Authentication to see if user was created

## Common Issues & Solutions

### Issue 1: "Default FirebaseApp is not initialized"

**Solution**: Ensure Firebase.initializeApp() is called in main.dart:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}
```

### Issue 2: "google-services.json not found"

**Solution**: 
- Make sure file is in `android/app/` directory
- File name must be exactly `google-services.json`
- Run `flutter clean` and `flutter pub get`

### Issue 3: Build fails with "Execution failed for task ':app:processDebugGoogleServices'"

**Solution**:
- Verify package name in `google-services.json` matches `applicationId` in `android/app/build.gradle.kts`
- Re-download the configuration file if needed

### Issue 4: "Permission denied" errors in Firestore

**Solution**:
- Verify security rules are published
- Check if user is authenticated
- Ensure rules allow the operation

## Testing Your Setup

### 1. Test Authentication

Create a test account:
- Email: test@example.com
- Password: test123456

### 2. Test Firestore

After registration, check:
1. Firebase Console > Authentication > Users (should show new user)
2. Firestore Database > users collection (should have user document)

### 3. Test Transactions

1. Create a second test account
2. Transfer money between accounts
3. Check Firestore > transactions collection

## FlutterFire CLI (Alternative Setup Method)

You can also use FlutterFire CLI for automatic configuration:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure your project
flutterfire configure
```

This will automatically:
- Create Firebase apps for all platforms
- Download configuration files
- Generate firebase_options.dart

## Security Considerations

### For Production:

1. **Update Firestore Rules**: Change from test mode to production rules
2. **Enable App Check**: Protect against abuse
3. **Set up proper indexes**: For better query performance
4. **Enable backup**: Regular Firestore backups
5. **Monitor usage**: Set up budget alerts

### Recommended Production Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId
        && request.resource.data.email == resource.data.email;
    }
    
    match /transactions/{transactionId} {
      allow read: if request.auth != null && 
        (resource.data.fromUserId == request.auth.uid || 
         resource.data.toUserId == request.auth.uid);
      allow create: if request.auth != null && 
        request.resource.data.fromUserId == request.auth.uid &&
        request.resource.data.amount > 0;
    }
    
    match /budgets/{budgetId} {
      allow read: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## Next Steps

After successful setup:

1. ✅ Run the app
2. ✅ Create test accounts
3. ✅ Test all features
4. ✅ Monitor Firebase Console for data
5. ✅ Review security rules
6. ✅ Set up proper error handling

## Support Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)

---

If you encounter any issues, refer to the official FlutterFire documentation or create an issue in the repository.
