# Quick Start Guide - E-Wallet App

## Prerequisites

- Flutter SDK 3.7+ installed
- Android Studio or VS Code with Flutter extensions
- Firebase account (free)
- Android/iOS emulator or physical device

## Quick Setup (5 minutes)

### 1. Install Dependencies ✅

```bash
cd e_wallet_app
flutter pub get
```

**Status**: Already completed! Dependencies installed successfully.

### 2. Set Up Firebase (Required)

You MUST set up Firebase before running the app. Follow these steps:

#### A. Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Click "Add project" → Name it "e-wallet-app"
3. Disable Google Analytics (optional)
4. Click "Create project"

#### B. Enable Authentication

1. In Firebase Console → Build → Authentication
2. Click "Get started"
3. Enable "Email/Password" sign-in method
4. Click "Save"

#### C. Create Firestore Database

1. In Firebase Console → Build → Firestore Database
2. Click "Create database"
3. Select "Start in test mode"
4. Choose your region
5. Click "Enable"

#### D. Add Android App to Firebase

1. In Firebase Console → Project Settings (gear icon)
2. Click Android icon → Add app
3. Enter package name: `com.example.e_wallet_app`
   (Find this in `android/app/build.gradle.kts`)
4. Download `google-services.json`
5. Place it in: `android/app/google-services.json`

#### E. Configure Android Build Files

**File: `android/build.gradle.kts`**

Add to buildscript dependencies:
```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}
```

**File: `android/app/build.gradle.kts`**

Add plugin:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Add this line
}
```

### 3. Update Firestore Security Rules

In Firebase Console → Firestore Database → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /transactions/{transactionId} {
      allow read: if request.auth != null && 
        (resource.data.fromUserId == request.auth.uid || 
         resource.data.toUserId == request.auth.uid);
      allow create: if request.auth != null;
    }
    
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
    }
  }
}
```

Click "Publish"

### 4. Run the App

```bash
# Check connected devices
flutter devices

# Run on connected device/emulator
flutter run
```

## First Use

### 1. Register Test Accounts

Create 2 accounts to test transfers:

**Account 1:**
- Email: user1@test.com
- Password: test123456
- Full Name: John Doe
- Phone: +1234567890

**Account 2:**
- Email: user2@test.com
- Password: test123456
- Full Name: Jane Smith
- Phone: +0987654321

### 2. Test Features

✅ **Home Screen**: View $10,000 initial balance
✅ **Transfer**: Send money from user1 to user2
✅ **Budget**: Create a budget for "Food" with $1000 limit
✅ **Add Expense**: Add a $50 food expense
✅ **History**: View all transactions

## Project Structure Overview

```
lib/
├── models/          # Data models (User, Transaction, Budget)
├── services/        # Firebase services (Auth, Transaction, Budget)
├── providers/       # State management (Provider)
├── screens/         # UI screens
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── transfer_screen.dart
│   ├── budget_screen.dart
│   └── transaction_history_screen.dart
└── main.dart        # App entry point
```

## Features Overview

### 🏠 Home Screen
- Current balance display
- Quick action buttons (Transfer, Budget, Transactions, Receive)
- Recent transaction history
- Pull to refresh

### 💸 Transfer Money
- Search users by email or phone
- Real-time balance validation
- Category selection
- Add transaction notes
- Atomic transactions (all or nothing)

### 💰 Budget Management
- Create category-based budgets
- Visual progress indicators
- Add expenses
- Track spending vs limit
- Color-coded alerts (green/orange/red)

### 📊 Transaction History
- Filter by type (All, Sent, Received, Expenses)
- Grouped by date
- Detailed transaction info
- Real-time updates

## Troubleshooting

### Issue: "Default FirebaseApp is not initialized"

**Solution**: Make sure `google-services.json` is in `android/app/`

### Issue: Build fails

**Solution**:
```bash
flutter clean
flutter pub get
flutter run
```

### Issue: Can't find users when searching

**Solution**: Make sure both users are registered and you're using exact email/phone

### Issue: Transfer fails

**Solution**: 
- Check sender has sufficient balance
- Verify Firestore security rules are published
- Check internet connection

## Verification Checklist

Before running, verify:

- [ ] Firebase project created
- [ ] Authentication enabled (Email/Password)
- [ ] Firestore database created
- [ ] Security rules published
- [ ] `google-services.json` in `android/app/`
- [ ] Google services plugin added to build.gradle.kts
- [ ] Dependencies installed (`flutter pub get`)
- [ ] No errors (`flutter analyze`)

## Next Steps

1. ✅ Run the app
2. ✅ Create test accounts
3. ✅ Test all features
4. ✅ Explore the code
5. ✅ Customize UI/features as needed

## Important Notes

⚠️ **This is a demonstration app**
- All transactions are simulated (no real money)
- Users only exist within the app
- No actual banking integration
- For educational purposes only

## Additional Resources

- 📖 Full README: `README.md`
- 🔥 Firebase Setup Guide: `FIREBASE_SETUP.md`
- 📱 Flutter Docs: https://flutter.dev/docs
- 🔥 Firebase Docs: https://firebase.google.com/docs

## Need Help?

1. Check `FIREBASE_SETUP.md` for detailed Firebase configuration
2. Check Firebase Console for errors
3. Run `flutter doctor` to verify Flutter installation
4. Check Firestore security rules are correct

---

**Setup Time**: ~5-10 minutes
**Difficulty**: Easy to Moderate

🎉 **Ready to start building your e-wallet app!**
