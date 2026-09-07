# 🎮 X7ero Games

<p align="center">
  <img width="512" height="512" alt="1" src="https://github.com/user-attachments/assets/072e9f6e-3d32-47f0-ad49-eb216596af1d" />

</p>

<h3 align="center">
  A Flutter Mobile Game Hub Powered by Playgama
</h3>

<p align="center">
  Discover, browse, and play a variety of online games from a single mobile application.
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.ait_daoud.x7ero_games">
    <img
      src="https://img.shields.io/badge/Google%20Play-Download%20the%20App-414141?style=for-the-badge&logo=google-play&logoColor=white"
      alt="Download X7ero Games on Google Play"
    />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Framework-02569B?style=flat-square&logo=flutter&logoColor=white"/>
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?style=flat-square&logo=dart&logoColor=white"/>
  <img src="https://img.shields.io/badge/GetX-State%20Management-8A2BE2?style=flat-square"/>
  <img src="https://img.shields.io/badge/REST-API-009688?style=flat-square"/>
  <img src="https://img.shields.io/badge/Android-Published-3DDC84?style=flat-square&logo=android&logoColor=white"/>
</p>

---

## 📱 About the Project

**X7ero Games** is a mobile game hub developed with **Flutter** and **Dart**, designed to provide users with a simple and engaging way to discover and play online games.

The application integrates with the **Playgama platform** through its APIs to retrieve and display available games dynamically.

The games themselves are **not developed from scratch inside this project**. Instead, X7ero Games acts as a mobile client that consumes the Playgama game catalog and provides users with a dedicated mobile experience for discovering and launching games.

The project focuses on:

* 📱 Mobile application development
* 🎨 User interface and user experience
* 🌐 REST API integration
* 🎮 Game catalog integration
* 🔄 Dynamic data management
* ⚡ Reactive state management
* 🧭 Application navigation
* 🚀 Android deployment

---

# ✨ Features

### 🎮 Game Discovery

Browse a dynamic collection of online games provided through the Playgama platform.

### 🗂️ Categories

Explore games through different categories to make game discovery easier.

### 🔎 Game Exploration

View game information, thumbnails, titles, and other available metadata.

### ▶️ Game Launching

Launch selected games directly from the mobile application.

### 🔄 Dynamic Content

Games and related information are retrieved dynamically through REST APIs instead of being hard-coded into the application.

### ⚡ Reactive State Management

The application uses **GetX** for reactive state management and automatic UI updates.

### 🧭 Navigation

GetX is also used to manage application navigation and routes.

### 💉 Dependency Injection

GetX dependency injection is used to manage controllers and application dependencies.

### 📱 Mobile-First Experience

The interface is designed specifically for mobile devices using Flutter.

### 🚀 Google Play Deployment

X7ero Games is publicly available on the Google Play Store.

---

# 📸 Application Screenshots

## 🏠 Home Screen

<p align="center">
  <img src="assets/screenshots/home.png" width="250" alt="X7ero Games Home Screen"/>
</p>

The home screen provides users with access to available games and allows them to quickly discover new content.

---

## 🗂️ Game Categories

<p align="center">
  <img src="assets/screenshots/categories.png" width="250" alt="X7ero Games Categories"/>
</p>

Games are organized into categories to help users explore different types of games.

---

## 🎮 Game Details

<p align="center">
  <img src="assets/screenshots/game-details.png" width="250" alt="X7ero Games Game Details"/>
</p>

The game details interface displays information about a selected game and provides an entry point to launch it.

---

## 🕹️ Gameplay

<p align="center">
  <img src="assets/screenshots/gameplay.png" width="250" alt="X7ero Games Gameplay"/>
</p>

Users can launch and play the selected game through the application.

---

# 🏗️ Architecture

X7ero Games follows a modular Flutter architecture based on a separation between:

* UI / Views
* GetX Controllers
* Services
* API integration
* Data Models

The general architecture can be represented as follows:

```text
┌──────────────────────────────────────┐
│              Flutter UI              │
│                                      │
│   Screens / Widgets / Components     │
└──────────────────┬───────────────────┘
                   │
                   ▼
┌──────────────────────────────────────┐
│          GetX Controllers            │
│                                      │
│  • State Management                  │
│  • Business Logic                   │
│  • Reactive State                   │
│  • Dependency Injection              │
└──────────────────┬───────────────────┘
                   │
                   ▼
┌──────────────────────────────────────┐
│           Service Layer              │
│                                      │
│  • API Services                      │
│  • Playgama Integration              │
│  • HTTP Requests                     │
└──────────────────┬───────────────────┘
                   │
                   │ HTTPS / REST
                   ▼
┌──────────────────────────────────────┐
│           Playgama API               │
│                                      │
│  • Game Catalog                      │
│  • Game Metadata                     │
│  • Game Assets                        │
│  • Game Information                  │
└──────────────────┬───────────────────┘
                   │
                   ▼
┌──────────────────────────────────────┐
│          Playgama Games              │
│                                      │
│           Online Games               │
└──────────────────────────────────────┘
```

---

# 🔄 Application Data Flow

The application retrieves game information from Playgama and exposes it to the Flutter interface through GetX controllers.

```text
        User
          │
          ▼
   Flutter Application
          │
          ▼
    GetX Controller
          │
          ▼
     API Service
          │
          ▼
     Playgama API
          │
          ▼
     JSON Response
          │
          ▼
      Game Model
          │
          ▼
    GetX Reactive State
          │
          ▼
      Flutter UI
          │
          ▼
    User selects game
          │
          ▼
      Game Launch
```

This approach keeps the user interface separated from API communication and application logic.

---

# 🧩 GetX Architecture

**GetX** is one of the main architectural components of X7ero Games.

It is used for:

### State Management

Reactive variables allow the UI to automatically update when application data changes.

```dart
final games = <Game>[].obs;
final isLoading = false.obs;
```

### Controllers

Controllers handle application logic and communicate with the service layer.

```dart
class GamesController extends GetxController {

  final games = <Game>[].obs;
  final isLoading = false.obs;

  Future<void> fetchGames() async {
    isLoading.value = true;

    try {
      final result = await gameService.getGames();
      games.assignAll(result);
    } finally {
      isLoading.value = false;
    }
  }
}
```

### Dependency Injection

GetX dependency injection helps manage services and controllers throughout the application lifecycle.

### Navigation

GetX route management is used to navigate between different application screens.

---

# 🌐 Playgama API Integration

X7ero Games integrates with the **Playgama platform** to retrieve game information and dynamically populate the application's catalog.

The application does not implement the individual games itself. Instead, it consumes the platform's APIs and presents the available game content through its Flutter interface.

The general integration process is:

```text
Flutter App
     │
     │ HTTP Request
     ▼
Playgama API
     │
     │ JSON Response
     ▼
Game Models
     │
     ▼
GetX Controller
     │
     ▼
Flutter UI
```

This API-driven approach makes the application dynamic and allows the game catalog to be updated without manually hard-coding every game into the mobile application.

---

# 🛠️ Technologies

## Mobile Development

| Technology  | Usage                                               |
| ----------- | --------------------------------------------------- |
| **Flutter** | Mobile application framework                        |
| **Dart**    | Programming language                                |
| **GetX**    | State management, navigation & dependency injection |

## Backend / API

| Technology       | Usage                             |
| ---------------- | --------------------------------- |
| **REST API**     | Communication with Playgama       |
| **HTTP**         | API requests                      |
| **JSON**         | Data exchange                     |
| **Playgama API** | Game catalog and game information |

## Development Tools

| Tool               | Usage                   |
| ------------------ | ----------------------- |
| **Git**            | Version control         |
| **GitHub**         | Source code management  |
| **Android Studio** | Android development     |
| **VS Code**        | Development environment |

## Deployment

* Android
* Google Play Store

---

# 📂 Project Structure

The project is organized around Flutter views, GetX controllers, services, and models.

```text
x7ero_games/
│
├── android/
├── ios/
│
├── assets/
│   ├── icon.png
│   │
│   └── screenshots/
│       ├── home.png
│       ├── categories.png
│       ├── game-details.png
│       └── gameplay.png
│
├── lib/
│   │
│   ├── models/
│   │   ├── game_model.dart
│   │   └── ...
│   │
│   ├── controllers/
│   │   ├── games_controller.dart
│   │   ├── category_controller.dart
│   │   └── ...
│   │
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── playgama_service.dart
│   │   └── ...
│   │
│   ├── views/
│   │   ├── home/
│   │   ├── categories/
│   │   ├── game_details/
│   │   └── game_player/
│   │
│   ├── widgets/
│   │   └── ...
│   │
│   ├── routes/
│   │   └── app_routes.dart
│   │
│   └── main.dart
│
├── pubspec.yaml
├── README.md
└── ...
```

> The structure above is an example representation. Adapt folder and file names to the exact structure of the repository.

---

# 🚀 Getting Started

## Prerequisites

Before running the project, make sure you have:

* Flutter SDK installed
* Dart SDK
* Android Studio or VS Code
* Android SDK
* Git

Verify your Flutter installation:

```bash
flutter doctor
```

---

## 1. Clone the Repository

```bash
git clone https://github.com/MohamedBoukouch/x7ero_games.git
```

Navigate to the project:

```bash
cd x7ero_games
```

---

## 2. Install Dependencies

Run:

```bash
flutter pub get
```

---

## 3. Run the Application

Connect an Android device or start an emulator.

Then execute:

```bash
flutter run
```

---

## 4. Build the APK

To generate a release APK:

```bash
flutter build apk --release
```

The APK will be generated in:

```text
build/app/outputs/flutter-apk/release/
```

---

# 📱 Download X7ero Games

X7ero Games is publicly available on the **Google Play Store**.

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.ait_daoud.x7ero_games">
    <img
      src="https://img.shields.io/badge/Google%20Play-Download%20X7ero%20Games-414141?style=for-the-badge&logo=google-play&logoColor=white"
      alt="Download X7ero Games"
    />
  </a>
</p>

### 👉 Google Play

**https://play.google.com/store/apps/details?id=com.ait_daoud.x7ero_games**

---

# 🔐 Configuration & Security

If the Playgama integration requires a partner identifier or other configuration values, these should be stored in the appropriate configuration layer rather than being scattered throughout the application code.

Avoid committing sensitive credentials or private API keys to GitHub.

For example:

```text
.env
```

can be excluded from version control when appropriate.

Add sensitive files to:

```text
.gitignore
```

---

# 🎯 Project Objectives

The main objectives of X7ero Games were to:

* Build a complete Flutter mobile application
* Integrate an external game platform through REST APIs
* Implement reactive state management with GetX
* Build a clean and responsive mobile interface
* Handle dynamic game data
* Implement navigation between application screens
* Consume and process JSON API responses
* Deploy a production Android application
* Publish the application on Google Play

---

# 💡 What I Developed

The project focuses on the development of the **mobile application layer and its integration with the Playgama platform**.

### My responsibilities included:

* 📱 Flutter mobile application development
* 🎨 UI/UX implementation
* ⚡ GetX state management
* 🧭 GetX navigation
* 💉 GetX dependency injection
* 🌐 REST API integration
* 🔄 Dynamic game catalog consumption
* 📦 JSON data handling
* 🧩 Data modeling
* 🎮 Game discovery and launching flow
* 🏗️ Application architecture
* 🐛 Debugging and testing
* 🚀 Android release and Google Play deployment

The individual games available through the platform are provided by the **Playgama ecosystem**; this project focuses on building the mobile experience and integrating the external game catalog.

---

# 📈 Future Improvements

Potential improvements for future versions include:

* 🔎 Advanced game search
* ⭐ Favorite games
* 🕘 Recently played games
* 📊 User game statistics
* 🔔 Notifications for newly added games
* 🎯 Personalized recommendations
* 🌍 Multi-language support
* 📱 Tablet optimization
* ⚡ Improved caching
* 📴 Better offline support for game metadata
* 👤 User profiles
* 🏆 Achievements and leaderboards

---

# 🔗 Useful Links

### 📱 Google Play

https://play.google.com/store/apps/details?id=com.ait_daoud.x7ero_games

### 💻 GitHub Repository

https://github.com/MohamedBoukouch/x7ero_games

### 🎮 Playgama

https://playgama.com/

### 🦋 Flutter

https://flutter.dev/

### ⚡ GetX

https://pub.dev/packages/get

---

# 👨‍💻 Author

## Mohamed Boukouch

**Software Engineering Student | Flutter & Web Developer**

Morocco 🇲🇦

<p align="left">
  <a href="https://github.com/MohamedBoukouch">
    <img src="https://img.shields.io/badge/GitHub-MohamedBoukouch-181717?style=for-the-badge&logo=github"/>
  </a>
</p>

---

# 📄 License

This repository contains the source code of the **X7ero Games** mobile application.

The games, game content, media, and third-party services integrated through Playgama remain subject to their respective owners' rights, licenses, and terms.

The project should not be interpreted as claiming ownership of third-party game content.

---

<p align="center">
  <strong>🎮 X7ero Games</strong>
  <br/>
  Discover. Explore. Play.
  <br/><br/>
  Built with ❤️ using Flutter & GetX
</p>
<img width="512" height="512" alt="1" src="https://github.com/user-attachments/assets/87ca2e30-b322-4aac-b40a-944e7be9c1f1" />
