# Fitness Tracker - AI-Powered Workout App

A production-ready Flutter mobile application for tracking workouts with Firebase backend and future AI coaching capabilities.

## 📱 About This Project

This is a **portfolio-quality** fitness tracking app built with clean architecture principles. It allows users to:
- ✅ Create an account and sign in
- 📊 Log workouts (exercises, sets, reps, weight)
- 📈 View workout history and stats
- 🤖 (Future) Get AI-powered training recommendations

## 🏗️ Architecture

The project follows **Clean Architecture** with three distinct layers:

```
lib/
├── core/                 # Shared code (theme, constants, widgets, utils)
├── features/             # Feature modules (auth, workout, dashboard)
│   └── [feature]/
│       ├── data/         # Firebase integration, repositories
│       ├── domain/       # Business logic (entities, interfaces)
│       └── presentation/ # UI (screens, widgets, state management)
└── main.dart            # App entry point
```

### Why Clean Architecture?

- **Testable**: Business logic is independent of UI and data sources
- **Scalable**: Easy to add features without changing existing code
- **Maintainable**: Clear separation of concerns
- **FlutterFlow-Compatible**: You can replace UI screens while keeping the logic

## 🛠️ Tech Stack

- **Flutter** 3.38.7 (Dart 3.10.7)
- **Firebase Auth** - User authentication
- **Cloud Firestore** - NoSQL database for workouts
- **Provider** - State management
- **Google AI Studio** (Planned) - AI coaching logic

## 🚀 Getting Started

### Prerequisites

1. **Flutter SDK** installed (you already have it in `D:\flutter_windows_3.38.7-stable\flutter`)
2. **Firebase account** (free tier is fine)
3. **Android Studio** or **VS Code** with Flutter extension
4. **Android device or emulator** for testing

### Step 1: Add Flutter to PATH (One-Time Setup)

To use `flutter` command from anywhere:

1. Open **System Environment Variables**:
   - Press `Win + R`, type `sysdm.cpl`, press Enter
   - Click "Advanced" tab → "Environment Variables"

2. Under "User variables", find or create `Path`
3. Click "Edit" → "New"
4. Add: `D:\flutter_windows_3.38.7-stable\flutter\bin`
5. Click "OK" on all windows
6. **Restart your terminal/IDE**

Verify with:
```powershell
flutter --version
```

### Step 2: Firebase Configuration

#### A. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add Project"
3. Name it "Fitness Tracker" (or your preference)
4. Disable Google Analytics (optional for MVP)
5. Click "Create Project"

#### B. Enable Firebase Services

In your Firebase project:

1. **Authentication**:
   - Go to "Build" → "Authentication"
   - Click "Get Started"
   - Enable "Email/Password" sign-in method

2. **Firestore Database**:
   - Go to "Build" → "Firestore Database"
   - Click "Create database"
   - Choose "Start in test mode" (we'll secure it later)
   - Select your region (closest to you)
   - Click "Enable"

#### C. Register Your App

**For Android:**

1. In Firebase Console, click "Add app" → Android icon
2. Enter Android package name: `com.fitnessapp.fitness_tracker`
3. Skip SHA-1 for now (optional, needed for Google Sign-In later)
4. Click "Register app"
5. **Download `google-services.json`**
6. Place it in: `d:/projects/training mvp/android/app/google-services.json`

**For iOS (if you plan to deploy):**

1. Click "Add app" → iOS icon
2. Enter iOS bundle ID: `com.fitnessapp.fitnessTracker`
3. Download `GoogleService-Info.plist`
4. Place it in: `d:/projects/training mvp/ios/Runner/GoogleService-Info.plist`

#### D. Update Android Configuration

Edit `android/build.gradle`:
```gradle
dependencies {
    classpath 'com.android.tools.build:gradle:8.1.0'
    classpath 'com.google.gms:google-services:4.4.0'  // Add this line
}
```

Edit `android/app/build.gradle`:
```gradle
apply plugin: 'com.android.application'
apply plugin: 'com.google.gms.google-services'  // Add this line
```

### Step 3: Install Dependencies

```powershell
cd "d:\projects\training mvp"
flutter pub get
```

### Step 4: Run the App

```powershell
# Connect your Android device or start an emulator
flutter devices

# Run the app
flutter run
```

## 📂 Project Structure Explained

### Core Layer (`lib/core/`)

Shared utilities used across all features:

- **`constants/firebase_constants.dart`** - Firestore collection names
- **`theme/app_theme.dart`** - App-wide design system (colors, text styles)
- **`utils/validators.dart`** - Form validation (email, password, numbers)
- **`widgets/loading_indicator.dart`** - Reusable loading spinner

### Auth Feature (`lib/features/auth/`)

User authentication:

**Domain Layer**:
- `entities/user_entity.dart` - Pure user model (no Firebase dependencies)
- `repositories/auth_repository.dart` - Interface defining auth operations

**Data Layer**:
- `repositories/firebase_auth_repository.dart` - Firebase implementation

**Presentation Layer**:
- `providers/auth_provider.dart` - State management (Provider pattern)
- `screens/login_screen.dart` - Login UI
- `screens/signup_screen.dart` - Sign up UI

### Workout Feature (`lib/features/workout/`)

Workout logging (ready to implement):

**Domain Layer**:
- `entities/exercise_entity.dart` - Single exercise (name, sets, reps, weight)
- `entities/workout_entity.dart` - Complete workout session
- `repositories/workout_repository.dart` - Interface (to be implemented)

**Data Layer**:
- `models/` - Firestore JSON conversion (to be implemented)
- `repositories/` - Firestore implementation (to be implemented)

**Presentation Layer**:
- `providers/` - Workout state management (to be implemented)
- `screens/` - Workout logging and history UI (to be implemented)

### Dashboard Feature (`lib/features/dashboard/`)

Main home screen after login:

- `screens/dashboard_screen.dart` - Landing page with quick actions

## 🔑 Key Concepts for Beginners

### What is Provider?

Provider is like a **notification system**:

1. Your data lives in a "Provider" (e.g., `AuthProvider`)
2. Widgets "listen" to the Provider
3. When data changes → Provider notifies widgets
4. Widgets automatically rebuild with new data

Example:
```dart
// Listening to AuthProvider
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    if (authProvider.isLoading) {
      return LoadingIndicator();
    }
    return Text('Welcome ${authProvider.currentUser?.email}');
  },
)
```

### What is a Repository?

A Repository is a **contract** between your UI and data source:

- **Interface** (contract): "I need user auth operations"
- **Implementation**: "I'll use Firebase to provide those operations"

**Why?**
- Easy to swap Firebase for another service
- Easy to test (mock the repository)
- UI doesn't care where data comes from

### Domain vs Data vs Presentation

Think of it like a restaurant:

- **Domain** (Kitchen): Pure cooking logic, recipes
- **Data** (Suppliers): Where ingredients come from
- **Presentation** (Dining Room): What customers see

Each layer only knows what it needs to know.

## 🧪 Testing the App

### Manual Testing Checklist

1. **Sign Up Flow**:
   - Open app → See login screen
   - Tap "Sign Up" → Fill form → Create account
   - Should land on dashboard

2. **Sign In Flow**:
   - Sign out from dashboard
   - Enter credentials → Log in
   - Should see dashboard again

3. **Firebase Verification**:
   - Open [Firebase Console](https://console.firebase.google.com)
   - Check "Authentication" → See your user
   - Check "Firestore Database" → It's ready for data

## 🎨 Integrating with FlutterFlow

You mentioned using FlutterFlow for UI prototyping. Here's how to integrate:

### Option 1: Replace Screens

1. Design your screen in FlutterFlow
2. Export/copy the widget code
3. Replace the corresponding screen in `lib/features/[feature]/presentation/screens/`
4. Keep using the same `Provider` for state management

### Option 2: Hybrid Approach

1. Use FlutterFlow for complex UI components
2. Keep the clean architecture for business logic
3. Import FlutterFlow widgets as needed

**Example**: Replace `login_screen.dart` with your FlutterFlow design, but keep using `AuthProvider.signIn()` for login logic.

## 📝 Next Steps

Now that the foundation is ready, you can:

1. ✅ **Test authentication** (sign up, login, logout)
2. 🔨 **Implement workout logging**:
   - Create workout form screen
   - Add Firestore repository for workouts
   - Build workout list screen
3. 📊 **Add statistics**:
   - Weekly workout count
   - Total volume lifted
   - Exercise frequency
4. 🤖 **Integrate AI coaching** (future):
   - Connect to Google AI Studio
   - Analyze workout patterns
   - Provide recommendations

## 🐛 Troubleshooting

### "Firebase not configured" Error

- Make sure you've placed `google-services.json` in `android/app/`
- Check that you added `apply plugin: 'com.google.gms.google-services'` in `android/app/build.gradle`

### App Won't Build

```powershell
# Clean build files
flutter clean
flutter pub get

# Try running again
flutter run
```

### "Developer Mode" Warning

The warning about symlinks is just an optimization tip. The app works fine without it.

To enable (optional):
1. Open Settings → "Update & Security" → "For developers"
2. Enable "Developer Mode"

## 📚 Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup)
- [Provider Package](https://pub.dev/packages/provider)
- [Clean Architecture in Flutter](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

## 🤝 Contributing

This is a portfolio project. Feel free to:
- Experiment with the codebase
- Add new features
- Improve the UI
- Refactor as you learn

## 📄 License

This is a personal portfolio project. Use it however you like!

---

**Built with ❤️ using Flutter and Firebase**

Need help? Check the implementation plan in `.gemini/antigravity/brain/[conversation-id]/implementation_plan.md`
