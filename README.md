# E-Wallet Mobile Application

A complete e-wallet mobile application built with Flutter and Firebase, featuring money transfers, budget management, and transaction tracking.

## Features

### 🏠 Home Screen
- Display current account balance
- Quick action buttons for all features
- Recent transaction history
- Pull-to-refresh to update balance

### 💸 Transfer Money
- Search users by email or phone number
- Send money to other users
- Category selection (transfer, food, shopping, transport, other)
- Add notes to transactions
- Real-time balance validation

### 💰 Budget Management
- Create budgets by category
- Set spending limits and time periods
- Track expenses against budgets
- Visual progress indicators
- Budget alerts when approaching limits
- Add expenses directly

### 📊 Transaction History
- View all transactions (sent, received, expenses)
- Filter by transaction type
- Grouped by date
- Detailed transaction information

### 🔐 Authentication
- Email/password registration and login
- User profiles with full name, email, phone
- Secure authentication with Firebase
- Initial balance of $10,000 for new users

## Tech Stack

- **Framework**: Flutter 3.7+
- **Backend**: Firebase (Authentication, Firestore)
- **State Management**: Provider
- **Database**: Cloud Firestore
- **UI**: Material Design 3

## Project Structure

```
lib/
├── models/
│   ├── user_model.dart
│   ├── transaction_model.dart
│   └── budget_model.dart
├── services/
│   ├── auth_service.dart
│   ├── transaction_service.dart
│   └── budget_service.dart
├── providers/
│   └── user_provider.dart
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── transfer_screen.dart
│   ├── budget_screen.dart
│   └── transaction_history_screen.dart
└── main.dart
```

## Firebase Setup

### 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: "e-wallet-app"
4. Follow the setup wizard

### 2. Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click "Get started"
3. Enable **Email/Password** sign-in method

### 3. Create Firestore Database

1. Go to **Firestore Database**
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose a Cloud Firestore location

### 4. Set up Firestore Security Rules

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
      allow create: if request.auth != null && 
        request.resource.data.fromUserId == request.auth.uid;
    }
    
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
    }
  }
}
```

### 5. Add Firebase to Your Flutter App

#### For Android:

1. In Firebase Console, click the Android icon
2. Register your app with package name (e.g., `com.example.e_wallet_app`)
3. Download `google-services.json`
4. Place it in `android/app/` directory
5. Update `android/build.gradle.kts`:
   ```kotlin
   buildscript {
       dependencies {
           classpath("com.google.gms:google-services:4.4.0")
       }
   }
   ```
6. Update `android/app/build.gradle.kts`:
   ```kotlin
   plugins {
       id("com.google.gms.google-services")
   }
   ```

## Installation & Running

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Firebase

Follow the Firebase setup steps above.

### 3. Run the App

```bash
flutter run
```

## Usage

### Register & Login
1. Create account with email, password, full name, and phone
2. Initial balance: $10,000

### Transfer Money
1. Tap **Transfer** button
2. Search recipient by email/phone
3. Enter amount and category
4. Confirm transfer

### Manage Budget
1. Tap **Budget** button
2. Create budgets by category
3. Add expenses
4. Track spending

### View History
1. Tap **Transactions** button
2. Filter by type
3. View detailed history

## Database Schema

### Users Collection
- email, fullName, phoneNumber, balance, createdAt

### Transactions Collection
- fromUserId, toUserId, amount, type, category, note, createdAt

### Budgets Collection
- userId, category, limitAmount, spentAmount, startDate, endDate, isActive

## Important Notes

⚠️ **This is a demonstration app**
- All transactions occur only between user accounts within the app
- No real banking integration
- For educational purposes only

## Troubleshooting

### Build Errors
```bash
flutter clean
flutter pub get
flutter run
```

### Firebase Issues
1. Verify Firebase configuration files are in correct location
2. Check internet connection
3. Ensure Firebase project is properly set up

## Future Enhancements
- QR code scanning
- Recurring transactions
- Dark mode
- Biometric authentication
- Transaction analytics

---

Made with ❤️ using Flutter and Firebase
