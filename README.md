# 🌱 Eco Patrol

[![Flutter](https://img.shields.io/badge/Built%20with-Flutter-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28?style=for-the-badge&logo=firebase)](https://firebase.google.com/)
[![Riverpod](https://img.shields.io/badge/State%20Management-Riverpod-blue?style=for-the-badge)](https://riverpod.dev/)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](./LICENSE)

**Eco Patrol** is a mobile application designed to empower citizens to report environmental waste issues and enable officers to manage and resolve them efficiently. Built with **Flutter**, it leverages **Firebase** for real-time data synchronization and **Clean Architecture** for maintainability.

> 📥 **Download the latest APK:** [**Get Eco Patrol v1.0**](https://github.com/hilmaayu/eco_patrol/releases/latest)

---

## 📸 Screenshots

|                 Login Screen                 |                  Register Screen                   |                  Dashboard (Citizen)                  |
| :------------------------------------------: | :------------------------------------------------: | :---------------------------------------------------: |
| ![Login Screen](docs/screenshots/login.jpeg) | ![Register Screen](docs/screenshots/register.jpeg) | ![Dashboard Citizen](docs/screenshots/dashboard.jpeg) |

|                   Create Report                    |                 Detail Report                  |                   Update Report (Admin)                    |
| :------------------------------------------------: | :--------------------------------------------: | :--------------------------------------------------------: |
| ![Create Report](docs/screenshots/add_report.jpeg) | ![Detail Report](docs/screenshots/detail.jpeg) | ![Update Report Admin](docs/screenshots/update_admin.jpeg) |

|                Dashboard (Admin)                |                  Settings Screen                   |                Dark Mode View                 |
| :---------------------------------------------: | :------------------------------------------------: | :-------------------------------------------: |
| ![Dashboard Admin](docs/screenshots/admin.jpeg) | ![Settings Screen](docs/screenshots/settings.jpeg) | ![Dark Mode](docs/screenshots/dark_mode.jpeg) |

---

## ✨ Key Features

### 👤 For Citizens (Users)

- **Secure Authentication:** Sign up and log in securely.
- **Smart Reporting:**
  - Capture photos directly from the camera or gallery.
  - **Auto-Compression:** Images are automatically compressed to save data and speed up uploads.
  - **Geo-Tagging:** Automatically captures GPS coordinates (Latitude/Longitude).
- **Real-time Dashboard:** Track the status of your reports (_Pending_ vs. _Completed_).
- **Visual Evidence:** View "Before" and "After" photos of the cleanup process.

### 👮 For Admins / Officers

- **Admin Dashboard:** Overview of all incoming reports from citizens.
- **Resolve Reports:** Mark reports as "Completed" by uploading **Proof of Work** photos and adding officer notes.
- **Moderation:** Ability to delete invalid or spam reports.

### 🎨 General

- **Dark Mode Support:** Fully adaptive UI for low-light environments.
- **Responsive Design:** Optimized for various screen sizes.

---

## 🛠️ Tech Stack & Architecture

This project follows **Clean Architecture** principles to ensure separation of concerns and scalability.

- **Framework:** Flutter (Dart 3.x)
- **State Management:** [Riverpod 2.x](https://pub.dev/packages/flutter_riverpod)
- **Backend:** Firebase Firestore (NoSQL Database)
- **Image Storage:** ImgBB API (Third-party Cloud Storage)
- **Local Storage:** Shared Preferences
- **Key Packages:**
  - `geolocator`: GPS services.
  - `image_picker`: Camera & Gallery access.
  - `flutter_dotenv`: Environment variable management.
  - `flutter_launcher_icons`: Adaptive app icons.

### 📂 Folder Structure

```text
lib/
├── controllers/      # Business Logic (The "Brain") - Connects UI & Services
│   ├── auth_controller.dart
│   ├── add_report_controller.dart
│   └── edit_report_controller.dart
├── core/             # Core Utilities & Constants
│   ├── constants/    # AppColors, AppStrings
│   └── utils/        # Date formatters, helpers
├── models/           # Data Models (ReportModel)
├── providers/        # Riverpod Providers (Dependency Injection)
├── screens/          # UI Layer (Widgets & Pages)
│   ├── auth/         # Login & Register Screens
│   ├── dashboard/    # Home & Widgets
│   ├── report/       # Add, Edit, Detail Screens
│   └── settings/     # App Settings
├── services/         # External Services (API, DB, Sensors)
│   ├── api/          # ImgBB Service
│   ├── database/     # Firestore Service
│   └── sensors/      # Camera & GPS Logic
└── main.dart         # Application Entry Point
```

---

## 🚀 Technical Highlights

**1. ImgBB Domain Mirroring:**

- The app implements a mechanism to automatically replace the standard i.ibb.co domain with accessible mirrors (e.g., `i.ibb.co.com`) to bypass ISP blocking in certain regions.

**2. Secure Environment Variables:**

- API Keys are not hardcoded. The project uses `.env` files which are excluded from version control (`.gitignore`) to prevent credential leaks.

**3. Optimized Image Handling:**

- Built-in logic resizes and compresses high-resolution camera photos (to 1080p / 70% quality) before uploading, ensuring fast performance even on slow networks.

---

## ⚙️ Installation & Setup Guide

Follow these steps to run the project locally.

### 1. Prerequisites

- [Flutter SDK](https://docs.flutter.dev/install/archive) installed.
- An IDE (VS Code or Android Studio).
- A Firebase Project.
- An API Key from [ImgBB](https://api.imgbb.com/).

### 2. Clone the Repository

```Bash
git clone https://github.com/hilmaayu/eco_patrol.git
cd eco_patrol
```

### 3. Install Dependencies

```Bash
flutter pub get
```

### 4. Configure Environment Variables

Create a file named `.env` in the root directory of the project. Add your ImgBB credentials:

```Code Snippet
# .env
IMGBB_API_KEY=paste_your_api_key_here
IMGBB_API_URL=[https://api.imgbb.com/1/upload](https://api.imgbb.com/1/upload)
```

### 5. Configure Firebase

- Create a project in the [Firebase Console](https://console.firebase.google.com/).
- Add an Android App (package name: `com.example.eco_patrol`).
- Download the `google-services.json` file.
- Place the file in: `android/app/google-services.json`.

### 6. Run the App

Connect your device or start an emulator, then run:

```Bash
flutter run
```

---

## 🔒 Security & Privacy

- **API Keys:** We use `.env` to protect sensitive API keys. If you fork this repo, ensure you use your own keys.
- **Database Rules:** Firestore security rules are configured to ensure users can only modify their own data, while Admins have oversight privileges.

---

## 🤝 Contributing

Contributions are welcome! If you have suggestions or bug reports, please open an issue or submit a pull request.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 👥 Authors

| Student   | Name   | Responsibility                       |
| --------- | ------ | ------------------------------------ |
| Student 1 | Dida   | Authentication & Profile Features    |
| Student 2 | Nadia  | Input Reporting & Sensor Integration |
| Student 3 | Badril | Dashboard & Data Listing             |
| Student 4 | Hilma  | Detail View & Edit Reporting Logic   |

---

_Made with ❤️ for a cleaner environment._
