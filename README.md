# MedCycle - Medical Waste Management System 🏥♻️

**MedCycle** is a comprehensive solution designed to streamline the process of medical waste collection, disposal, and recycling. The project consists of a mobile application for users/hospitals and a robust backend for management and tracking.

---

## 🚀 Key Features

- **🔐 Secure Authentication**: Integrated login and signup system for healthcare providers and individuals.
- **📋 Waste Requests**: Easily create and track requests for medical waste collection.
- **📍 Collection Points**: Geo-location services to find the nearest waste collection centers.
- **♻️ Recycling Programs**: Specialized workflows for different types of medical waste recycling.
- **🎁 Rewards System**: Earn points and rewards for participating in safe waste disposal practices.
- **🔔 Real-time Notifications**: Sound-enabled alerts for request status updates and point awards.
- **📊 Analytics Dashboard**: (Via Laravel Backend) Complete overview of waste trends and stats.

---

## 🛠 Technical Stack

### **Frontend (Mobile App)**
- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: Provider
- **Local Storage**: Shared Preferences
- **Services**: Geolocator, Google Fonts, HTTP, Local Notifications, Audioplayers.

### **Backend (API & Admin)**
- **Framework**: [Laravel](https://laravel.com/) (PHP)
- **Database**: MySQL
- **Pattern**: MVC / REST API

---

## 📁 Project Structure

```text
├── lib/                  # Flutter mobile application source code
│   ├── features/         # Core application features (auth, requests, rewards, etc.)
│   ├── core/             # Shared utilities and configurations
│   └── data/             # Data models and API services
├── backend_laravel/      # Laravel backend source code and API
├── assets/               # Images, icons, and app resources
└── pubspec.yaml          # Flutter dependencies and project metadata
```

---

## 🏁 Getting Started

### **Flutter App**
1. Ensure Flutter SDK is installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch the app on your device/emulator.

### **Laravel Backend**
1. Navigate to `backend_laravel`.
2. Run `composer install` & `php artisan migrate`.
3. Start the server using `php artisan serve`.

---

## 👨‍💻 Developed By
**Mohamed Rabei**

---
*Created for test2 project - 2024*
