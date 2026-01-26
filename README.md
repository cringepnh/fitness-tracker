# 📱 Smart Strength: My First App Development Project

## 1. Introduction

Smart Strength is a mobile application I am building to track gym workouts. This is my first step into software development, created as a portfolio project to demonstrate my ability to learn new technologies, structure data, and solve real-world problems.

## 2. 💡 The Motivation: Why I Built This

The idea came from my own personal struggle. I have been going to the gym for a while, but I often had long pauses between training periods. Every time I returned to the gym, I faced the same annoying problem: I couldn't remember what weights I was lifting last time.

I tried using standard "Notes" apps, but they felt outdated, unorganized, and slow to use while training. I realized I needed a dedicated tool—one that was simple, fast, and kept my history organized.

Instead of just downloading another app, I decided to use this as an opportunity to learn how to build one myself.

## 3. 🎯 Project Goals

Since I am new to programming, my main goals for this project were:

- **Learn the Logic**: Understand how apps work "under the hood" (databases, user authentication, data flow).
- **Solve a Real Problem**: Build a functional MVP (Minimum Viable Product) that I can actually use in the gym.
- **Prepare for University**: Create a strong foundation for my future Computer Science studies.

## 4. 🛠️ Tech Stack

I do not have a background in coding yet, so I used FlutterFlow (a visual development platform) to prototype the UI, then translated it into clean Flutter code with a proper architecture.

| Layer | Technology |
|-------|------------|
| 📱 Frontend | Flutter (Dart) |
| 🔥 Backend | Google Firebase (Auth & Firestore) |
| 🧠 State | Provider (ChangeNotifier) |
| 🏗️ Architecture | Clean Architecture (Domain/Data/Presentation) |

## 5. 🚀 Current Status & Features

The project is currently in active development.

### ✅ Completed Features

- **Authentication**: Users can securely Sign Up and Log In.
- **Onboarding**: The app collects and saves user details (Height, Weight, Experience Level, Goals).
- **Profile Management**: View and edit profile information (weight, height, age, gender, goal, experience).
- **Exercise Database**:
  - "System" exercises are visible to everyone.
  - Users can create their own "Custom" exercises (visible only to them).
- **Workout Structure**:
  - Create a new workout session.
  - Select exercises and add them to the active session list.
  - Rename workouts.
- **Set Logging**: ✨ **NEW!** Input specific weights and reps for each exercise.
- **Exercise History**: ✨ **NEW!** View past performance for each exercise.

### 🚧 Currently Building (Next Steps)

- **Timer**: Adding a duration tracker for the workout.
- **Full History View**: Displaying all past workouts with detailed statistics.
- **AI Coach Integration**: Safety-focused training assistant.

## 6. 🧠 What I Learned So Far

Building this project is teaching me that coding is about more than just writing text—it is about structuring data.

- I learned how to organize a NoSQL database (Firestore).
- I learned the difference between "creating" a document and "updating" one.
- I learned how to filter data so users only see what they are supposed to see.
- I learned about Clean Architecture and separating concerns (domain, data, presentation layers).
- I learned about state management with Provider pattern.

## 7. 🗺️ Future Roadmap & Vision

While the current MVP focuses on data capture and storage, the architecture has been designed to support advanced features in future iterations.

### 🤖 AI & Data Intelligence (Planned)

The database schema (User -> Workouts -> Exercises -> Sets) was specifically structured to feed a future AI logic layer. The goal is not to create a "magic" fitness bot, but a conservative, safety-focused training assistant.

- **Data Analysis**: The AI will eventually process historical data points including total volume, intensity (weight/reps), and frequency to detect plateaus or overtraining.
- **Context Awareness**: By combining hard data (logs) with soft data (user-inputted "energy levels"), the system will offer context-aware advice.
- **Conservative Logic**: The prompt engineering will prioritize safety. For example, if a user returns after a 3-week break (detected via timestamps), the AI will suggest a "deload" session rather than a personal best attempt.

### 📊 Data Visualization & Insights

Currently, the app stores raw data. The next phase of development focuses on transforming this data into actionable insights:

- **Trend Analysis**: Visualizing Strength vs. Time for specific compound movements.
- **Comparative Metrics**: Week-over-week volume comparisons to ensure progressive overload.
- **Percentage-Based Progress**: Displaying clear indicators (e.g., "+5% strength increase since last month").

### 🎨 Design Philosophy

My approach to this project follows a strict "Data First, Pixels Second" philosophy:

- **MVP Phase (Current)**: Prioritize database integrity, correct state management, and logical user flows. Visuals are kept minimal.
- **Expansion Phase**: Once the data pipeline is proven robust, visual complexity (charts, animations, advanced dashboards) will be introduced.
- **Simplicity**: Future features will adhere to the constraint of "explainability." Users should always understand why a recommendation is made.

---

## 📁 Project Structure

```
lib/
├── core/                    # Shared utilities (theme, validators)
├── features/
│   ├── auth/                # Authentication (login, signup, onboarding)
│   ├── dashboard/           # Home screen
│   └── workout/             # Exercise library & workout tracking
│       ├── widgets/
│       │   ├── set_entry_widget.dart       # Log weight/reps
│       │   ├── exercise_history_widget.dart # View exercise history
│       │   └── rename_workout_widget.dart   # Rename workouts
│       └── screens/
│           ├── profile_screen.dart          # View profile
│           └── edit_profile_screen.dart     # Edit profile
└── main.dart
```

## 🔧 Getting Started

1. Clone the repository
2. Run `flutter pub get`
3. Add your `google-services.json` to `android/app/`
4. Run `flutter run`
