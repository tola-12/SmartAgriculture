# 🌾 Smart Seed Traceability & Agricultural Advisory System (Smart Agri)

A full-stack mobile application designed to provide Cambodian farmers with reliable, localized (Khmer & English) agricultural advisory services, stage-by-stage cultivation guides, and pest/disease management, alongside role-based administrative data governance.

Developed as a Senior Year 4 Information Technology project at the **National University of Battambang (NUBB)**.

---

## 🛠️ Tech Stack & Architecture

- **Mobile Frontend:** Flutter (Dart 3.14), MVVM Architecture, `Provider` (State Management), `GoRouter` (Navigation), `Dio` (HTTP Client), `SharedPreferences` (Local Token Persistence).
- **Backend API:** Laravel 12 (PHP 8.3), RESTful API, Laravel Sanctum (Bearer Token Authentication & Role-Based Access Control).
- **Database:** MySQL 8.4 (managed via ServBay & TablePlus).

---

## 📂 Project Structure

```text
SmartAgriculture/
├── backend/                  # Laravel 12 REST API
│   ├── app/
│   │   ├── Http/Controllers/Api/
│   │   │   ├── AuthController.php
│   │   │   └── CropController.php
│   │   └── Models/
│   │       ├── User.php
│   │       ├── Crop.php
│   │       ├── CultivationGuide.php
│   │       └── PestDisease.php
│   ├── database/
│   │   ├── migrations/
│   │   └── seeders/CropDataSeeder.php
│   └── routes/api.php
├── mobile/                   # Flutter MVVM Mobile App
│   └── lib/
│       ├── models/           # CropModel, UserModel, CultivationGuideModel, PestDiseaseModel
│       ├── services/         # ApiService (Dio + Interceptor Headers)
│       ├── repositories/     # CropRepository (Error Handling & Data Mapping)
│       ├── viewmodels/       # AuthViewModel, CropViewModel (ChangeNotifier)
│       ├── views/            # CropListScreen, CropDetailScreen, CropFormScreen, LoginScreen
│       └── main.dart         # MultiProvider & GoRouter Configuration
├── database/
│   └── schema.sql            # Exported MySQL Database Structure
└── docs/
    └── API_Documentation.md  # RESTful API Endpoints Specification

    