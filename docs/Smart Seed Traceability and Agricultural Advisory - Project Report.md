# 🌾 Smart Seed Traceability and Agricultural Advisory System (Smart Agri)

> **Comprehensive Project Report & Technical Architecture**

---

## 1. Project Overview & Institutional Header

| Field | Details |
| :--- | :--- |
| **Project Title** | Smart Seed Traceability and Agricultural Advisory System (**Smart Agri**) |
| **Document Type** | Technical Project Report & Senior Thesis Architectural Foundation |
| **Academic Course** | Mobile Application Development (Year 4, Semester 1, Academic Year 2026–2027) |
| **Institution** | National University of Battambang (NUBB) — Faculty of Science and Technology, Department of Information Technology |
| **Author / Lead Developer** | Hor Tola (ហោ តុលា) — GitHub: [`tola-12`](https://github.com/tola-12) |
| **Course Instructor & Advisor** | Mr. Ang Sophea ([angsophea@gmail.com](mailto:angsophea@gmail.com)) |
| **Publication Date** | December 2026 |

---

## 2. Executive Summary & Problem Statement

### 2.1 Agricultural Background & Local Challenges

Agriculture forms the backbone of the economy in the Battambang region of northwestern Cambodia. Despite rapid technological modernization, smallholder farmers still face structural and informational barriers:

- **Fragmented Knowledge Access:** Agricultural extension advice is scattered across physical flyers, informal social media channels, and unverified third-party groups. Comprehensive step-by-step guides written in native Khmer are rarely localized for specific regional crop varieties.
- **Delayed Disease & Pest Identification:** Crop losses remain high due to delayed diagnosis of endemic pests and plant diseases. Farmers lack a direct, structured catalog specifying symptoms, preventive measures, and targeted treatment workflows.
- **Lack of Data Transparency:** The local market suffers from unverified seed distribution. Farmers frequently acquire low-yield or disease-vulnerable seeds without verification of origin, purity, or institutional backing.

### 2.2 Project Objectives

The **Smart Agri** initiative delivers a cross-platform mobile solution connected to a centralized RESTful backend API. The system provides:

1. **Bilingual Advisory Support:** Seamless access to crop cultivation guidelines in native Khmer (`km`) alongside English (`en`) and botanical scientific nomenclature.
2. **Comprehensive Agronomic Knowledge Base:** Step-by-step stage management (durations, soil preparation, sowing, care) paired with actionable pest and disease mitigation workflows.
3. **Verified Data Governance:** Role-based access control (RBAC) allowing administrators to manage verified crops and seed sources while giving farmers fast access to reliable data.
4. **Scalable Architectural Foundation:** Clean MVVM + Repository architecture built to support future offline synchronization, QR-based seed traceability, and on-device AI diagnosis.

---

## 3. System Architecture & Technology Stack

### 3.1 Architectural Overview

Smart Agri uses a decoupled **Client-Server** model. The Flutter mobile client handles presentation logic, navigation, and local state, communicating with a Laravel REST API over HTTP/HTTPS using JSON payloads and Bearer token authentication.

```text
+-----------------------------------------------------------------------------------+
|                            MOBILE CLIENT (Flutter App)                            |
|            [ Views ] <---> [ ViewModels ] <---> [ Repositories / Dio ]            |
+-----------------------------------------------------------------------------------+
                                          |
                                (REST API via HTTP / JSON)
                                          v
+-----------------------------------------------------------------------------------+
|                             BACKEND SERVER (Laravel 13)                           |
|  [ Sanctum Middleware ] <---> [ API Controllers ] <---> [ Eloquent ORM / Models ] |
+-----------------------------------------------------------------------------------+
                                          |
                                    (SQL Queries)
                                          v
+-----------------------------------------------------------------------------------+
|                            DATABASE (MySQL 8.4 / SQLite)                          |
|             `users`  |  `crops`  |  `cultivation_guides`  |  `pests_diseases`     |
+-----------------------------------------------------------------------------------+
```

### 3.2 Mobile Client Execution Pipeline (MVVM + Repository Pattern)

- **View Layer (UI):** Declarative Flutter widgets responsible for rendering state and dispatching user actions.
- **ViewModel Layer (State Management):** Built on `ChangeNotifier` and injected via `MultiProvider` (`AuthViewModel`, `CropViewModel`). Handles loading/error states, search filtering, and notifies listeners on updates.
- **Repository Layer (`CropRepository`):** Converts raw JSON responses into strongly typed Dart models (`CropModel`, `CultivationGuideModel`, `PestDiseaseModel`) and translates `DioException` failures into user-friendly Khmer error messages.
- **Service Layer (`ApiService`):** Configured `Dio` HTTP client managing Bearer `Authorization` headers and dynamic base URL selection:
  - **Android Emulator:** `http://10.0.2.2:8000/api`
  - **iOS Simulator / macOS / Web:** `http://127.0.0.1:8000/api`
  - **Production:** Configurable HTTPS API host

### 3.3 Backend API Architecture (Laravel 13)

- **Authentication & RBAC:** Public registration always assigns the `farmer` role; protected endpoints require a valid Laravel Sanctum Bearer token, and crop write operations (`POST`, `PUT`, `DELETE`) enforce `role === 'admin'`.
- **Relational Queries:** `CropController@show` uses Eloquent eager loading (`Crop::with(['cultivationGuides', 'pestsDiseases'])`) to prevent N+1 query overhead.

### 3.4 Technology Stack Summary

| Architectural Layer | Technology / Framework | Version / Package | Primary Technical Role |
| :--- | :--- | :--- | :--- |
| **Mobile Frontend** | Flutter SDK | Dart `^3.14.0` / Flutter `3.50.x` | Cross-platform UI compilation for Android, iOS, macOS, and Web |
| **State Management** | Provider | `provider: ^6.1.5+1` | Dependency injection & reactive ViewModel state management |
| **HTTP & Routing** | Dio & GoRouter | `dio: ^5.11.1`, `go_router: ^18.1.5` | Network client, Bearer auth headers, and declarative routing |
| **Storage & Tokens** | Shared Preferences | `shared_preferences: ^2.5.6` | Local persistence for Sanctum session tokens & user profile |
| **Backend Framework** | Laravel Framework | `^13.17` (PHP `^8.3`) | RESTful API backend, validation, and business logic |
| **Authentication** | Laravel Sanctum | `^4.0` | Token-based HTTP authentication for protected endpoints |
| **Database Engine** | MySQL / SQLite | MySQL 8.4 (prod/dev), SQLite (tests) | Relational data persistence with cascading foreign keys |
| **Dev Environment** | ServBay / TablePlus | macOS Stack | Local PHP/MySQL orchestration & GUI database management |
| **Code Formatting** | Laravel Pint | `^1.27` (Laravel preset) | Automated code style verification and formatting for PHP |
| **Version Control** | Git & GitHub | [`tola-12/SmartAgriculture`](https://github.com/tola-12/SmartAgriculture) | Source control management |

---

## 4. Database Design & Relational Schema

The underlying relational database (`smart_agriculture`) uses normalized tables with `ON DELETE CASCADE` foreign keys to preserve data integrity across crops, cultivation stages, and pest/disease records.

```text
  +----------------------+         +-----------------------+         +------------------------+
  |        users         |         |         crops         |         |   cultivation_guides   |
  +----------------------+         +-----------------------+         +------------------------+
  | PK id                |         | PK id                 |----<    | PK id                  |
  |    name              |         |    name_en            |         | FK crop_id             |
  |    email (UNIQUE)    |         |    name_kh            |         |    stage_name_kh       |
  |    email_verified_at |         |    scientific_name    |         |    step_order          |
  |    role              |         |    description_kh     |         |    instructions_kh     |
  |    password          |         |    image_url          |         |    duration_days       |
  |    remember_token    |         |    source_name        |         |    created_at / updated  |
  |    created_at / upd  |         |    is_verified        |         +------------------------+
  +----------------------+         |    created_at / upd   |
                                   +-----------------------+         +------------------------+
                                               |                     |     pests_diseases     |
                                               |                     +------------------------+
                                               +--------------------<| PK id                  |
                                                                     | FK crop_id             |
                                                                     |    name_kh             |
                                                                     |    type                |
                                                                     |    symptoms_kh         |
                                                                     |    prevention_kh       |
                                                                     |    treatment_kh        |
                                                                     |    created_at / updated  |
                                                                     +------------------------+
```

### 4.1 Entity Specifications

#### 1. `users`
Stores user profiles, authentication credentials, and access roles.

- `id`: Big unsigned integer, Primary Key, Auto-Increment
- `name`: String (255) — display name
- `email`: String (255), Unique — login identifier
- `email_verified_at`: Timestamp, Nullable
- `role`: String (255), Default `'farmer'` — `'farmer'` or `'admin'`
- `password`: String (255) — hashed via Laravel `'hashed'` cast
- `remember_token`: String (100), Nullable
- `created_at` / `updated_at`: Timestamps, Nullable

#### 2. `crops`
Stores master crop data, bilingual names, verification flags, and source attribution.

- `id`: Big unsigned integer, Primary Key, Auto-Increment
- `name_en`: String (255) — English common name
- `name_kh`: String (255) — Khmer name
- `scientific_name`: String (255), Nullable — botanical taxonomy name
- `description_kh`: Text — localized crop description
- `image_url`: String (255), Nullable — crop image URL
- `source_name`: String (255), Default `'Synthetic Sample Data'` — data provenance
- `is_verified`: Boolean, Default `false` — official vs. sample data badge
- `created_at` / `updated_at`: Timestamps, Nullable

#### 3. `cultivation_guides`
Stores sequential stage-by-stage instructions for crop cultivation.

- `id`: Big unsigned integer, Primary Key, Auto-Increment
- `crop_id`: Foreign Key -> `crops(id)` (`ON DELETE CASCADE`)
- `stage_name_kh`: String (255) — localized stage header (e.g., `ការរៀបចំដី`)
- `step_order`: Integer, Default `1` — stage sequence order
- `instructions_kh`: Text — detailed actionable instructions
- `duration_days`: Integer, Nullable — expected stage duration in days
- `created_at` / `updated_at`: Timestamps, Nullable

#### 4. `pests_diseases`
Stores biological threats, symptoms, prevention, and treatment strategies.

- `id`: Big unsigned integer, Primary Key, Auto-Increment
- `crop_id`: Foreign Key -> `crops(id)` (`ON DELETE CASCADE`)
- `name_kh`: String (255) — pest or disease name
- `type`: Enum (`'pest'`, `'disease'`), Default `'disease'`
- `symptoms_kh`: Text — observable symptoms
- `prevention_kh`: Text — preventive practices
- `treatment_kh`: Text — recommended treatment steps
- `created_at` / `updated_at`: Timestamps, Nullable

---

## 5. RESTful API Specification

### 5.1 Standard Request Headers

```http
Accept: application/json
Content-Type: application/json
Authorization: Bearer <sanctum_api_token>
```

### 5.2 Endpoint Summary

| HTTP Method | API Endpoint | Access Level | Controller Method | Functional Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/register` | Public | `AuthController@register` | Register a new `farmer` user and issue Sanctum token |
| `POST` | `/api/login` | Public | `AuthController@login` | Authenticate credentials and issue Sanctum Bearer token |
| `POST` | `/api/logout` | Protected (`auth:sanctum`) | `AuthController@logout` | Revoke the active session's access token |
| `GET` | `/api/crops` | Public | `CropController@index` | Fetch list of all crops |
| `GET` | `/api/crops/{id}` | Public | `CropController@show` | Fetch single crop with `cultivation_guides` and `pests_diseases` |
| `POST` | `/api/crops` | Protected (Admin only) | `CropController@store` | Create a new crop record |
| `PUT` | `/api/crops/{id}` | Protected (Admin only) | `CropController@update` | Update an existing crop record |
| `DELETE` | `/api/crops/{id}` | Protected (Admin only) | `CropController@destroy` | Delete a crop and cascade-delete child records |

### 5.3 Sample Request & Response Payloads

#### 1. Authenticate User (`POST /api/login`)

Request Body:
```json
{
  "email": "admin@smartagri.com",
  "password": "12345678"
}
```

Response Payload (`200 OK`):
```json
{
  "status": "success",
  "message": "ចូលប្រើប្រាស់បានជោគជ័យ",
  "user": {
    "id": 1,
    "name": "Tola Admin",
    "email": "admin@smartagri.com",
    "role": "admin"
  },
  "token": "1|qX8zL90kPwM2VnRt7YuI3O4p5A6s7D8f9G0h1J2k"
}
```

#### 2. Retrieve Detailed Crop Entity (`GET /api/crops/1`)

Response Payload (`200 OK`):
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name_en": "Rice",
    "name_kh": "ស្រូវ",
    "scientific_name": "Oryza sativa",
    "description_kh": "ស្រូវគឺជាដំណាំស្បៀងអាហារចម្បងរបស់ប្រជាជនកម្ពុជា...",
    "image_url": null,
    "source_name": "Synthetic Sample Data",
    "is_verified": false,
    "cultivation_guides": [
      {
        "id": 1,
        "crop_id": 1,
        "stage_name_kh": "ដំណាក់កាលទី ១៖ ការរៀបចំដី និងជ្រើសរើសពូជ",
        "step_order": 1,
        "instructions_kh": "ភ្ជួររាស់ដីឱ្យបាន ២-៣ ដង ដើម្បីកម្ចាត់ស្មៅ និងពង្រាបដីឱ្យស្មើល្អ...",
        "duration_days": 14
      }
    ],
    "pests_diseases": [
      {
        "id": 1,
        "crop_id": 1,
        "name_kh": "មមាចត្នោត (Brown Planthopper)",
        "type": "pest",
        "symptoms_kh": "ដើមស្រូវប្រែពណ៌លឿង រួចក្រៀមស្វិតជាដុំៗ (ឆេះមមាច) នៅគល់ស្រូវ។",
        "prevention_kh": "កុំព្រោះស្រូវញឹកពេក ជៀសវាងការប្រើជីអ៊ុយរ៉េលើសកម្រិត...",
        "treatment_kh": "បង្ហូរទឹកចេញពីស្រែរយៈពេល ៣-៤ ថ្ងៃ និងប្រើថ្នាំកម្ចាត់សត្វល្អិត..."
      }
    ]
  }
}
```

*(See [`docs/API_Documentation.md`](./API_Documentation.md) for the complete endpoint specification.)*

---

## 6. Mobile Application Architecture (Flutter MVVM)

### 6.1 Directory Structure

```text
mobile/lib/
├── main.dart                     # Entry point initializing SmartAgricultureApp, MultiProvider & GoRouter
├── models/                       # Strongly typed data models with JSON serialization
│   ├── crop_model.dart           # CropModel, CultivationGuideModel, PestDiseaseModel
│   └── user_model.dart           # UserModel & role helper (isAdmin)
├── services/                     # Network client configuration
│   └── api_service.dart          # Dio client with platform baseUrl & Bearer token management
├── repositories/                 # Repository layer encapsulating API calls & Dio error mapping
│   └── crop_repository.dart
├── viewmodels/                   # Business logic, search state & auth persistence
│   ├── auth_viewmodel.dart       # Login, register, logout & SharedPreferences persistence
│   └── crop_viewmodel.dart       # Crop CRUD, search filtering & detail fetching
└── views/                        # UI screens
    ├── crop_list_screen.dart     # Main dashboard with bilingual search & admin FAB
    ├── crop_detail_screen.dart   # Nested cultivation guides, pests/diseases & verification badge
    ├── crop_form_screen.dart     # Unified Create/Edit form for admins
    └── login_screen.dart         # Login & farmer registration portal
```

### 6.2 Screen-by-Screen Functional Architecture

1. **`CropListScreen` (`/`)**
   - **Bilingual Dynamic Search:** Real-time client-side search bar (`TextField`) with clear button filtering records against both `name_kh` and `name_en`.
   - **State Handling & Refresh:** Displays loading spinners, retryable network error views, empty search feedback, and an AppBar refresh action.
   - **Role-Based UI Controls:** Shows Login/Logout in the AppBar via `AuthViewModel`, and reveals the Floating Action Button (`+ បន្ថែមដំណាំ`) only when `authVM.isAdmin` is `true`.

2. **`CropDetailScreen` (`/crop-detail`)**
   - **Detail Fetching:** Calls `CropViewModel.fetchCropDetail(id)` using the shared authenticated `ApiService` to load cultivation guides and pests/diseases.
   - **Data Verification Badge:**
     - **Green Badge (`ទិន្នន័យផ្លូវការ`):** Displayed when `isVerified == true`.
     - **Orange Badge (`ទិន្នន័យសាកល្បង`):** Displayed when `isVerified == false`.
   - **Agronomic Cards & Admin Actions:** Renders ordered cultivation stage cards and pest/disease cards (symptoms, prevention, treatment). Admins see Edit and Delete actions with confirmation dialogs and error feedback.

3. **`CropFormScreen` (`/add-crop` & `/edit-crop`)**
   - **Form Validation:** Uses `GlobalKey<FormState>` to validate required Khmer/English names and descriptions.
   - **Unified Create/Edit Mode:** Preserves existing `imageUrl` on update, provides a `Verified Data` switch (`is_verified`), and works cleanly with the backend's default `source_name` fallback.

4. **`LoginScreen` (`/login`)**
   - **Login & Registration:** Single screen toggling between Login and Farmer Registration (`POST /api/register` always assigns `'farmer'`; admin accounts use existing admin credentials such as the seeded `admin@smartagri.com`).
   - **Session Persistence:** Saves token and user JSON in `SharedPreferences` and restores `Authorization: Bearer <token>` on startup.

---

## 7. Quality Assurance, Testing & Technical Challenges Resolved

### 7.1 Testing & Quality Metrics

- **Backend Code Style (`./vendor/bin/pint --test`):** Passes with 0 formatting issues.
- **Backend Automated Tests (`php artisan test`):** 8 tests (39 assertions) passing, covering public crop listing/detail relations, Sanctum auth, farmer `403` RBAC protection, admin CRUD, and `source_name` fallback handling.
- **Flutter Static Analysis (`flutter analyze`):** Passes with **No issues found**.
- **Flutter Tests (`flutter test`):** 2 tests passing in `mobile/test/widget_test.dart`, verifying crop list rendering, bilingual search filtering/clearing, and nested JSON parsing (`CultivationGuideModel` & `PestDiseaseModel`).

### 7.2 Engineering Challenges & Fixes

| # | Challenge | Root Cause | Resolution |
| :--- | :--- | :--- | :--- |
| 1 | **Empty `source_name` SQL 500 error** | `CropController` assigned the default `source_name` *before* `$request->validate()`, and `crops.source_name` is `NOT NULL`. | Moved the `'Synthetic Sample Data'` fallback *after* validation in `store()` and `update()`. |
| 2 | **Eloquent table mismatch (`PestDisease`)** | Default snake_case pluralization resolved `PestDisease` to `pest_diseases`, while the migration created `pests_diseases`. | Added `protected $table = 'pests_diseases';` on `PestDisease` and fixed the migration's `down()` method. |
| 3 | **Public registration & RBAC gap** | Public `/register` allowed passing `role: admin`, and `/crops` write routes lacked server-side admin checks. | Forced `'farmer'` on `/register`, added `ensureAdmin()` (`403`) on `CropController` write methods, and updated `LoginScreen`. |
| 4 | **Mobile dependency & edit bugs** | `CropRepository` was misplaced under `models/`, `CropDetailScreen` created an unauthenticated `ApiService()`, and editing wiped `image_url`. | Moved `CropRepository` to `repositories/`, routed detail fetches through `CropViewModel`, preserved `imageUrl`, and fixed Android/macOS network configs. |

---

## 8. Project Deliverables & Future Expansion Roadmap

### 8.1 Project Deliverables Checklist

- [x] **Source Code Repository:** Published on GitHub ([`tola-12/SmartAgriculture`](https://github.com/tola-12/SmartAgriculture))
- [x] **API Documentation:** RESTful API specification in [`docs/API_Documentation.md`](./API_Documentation.md)
- [x] **Automated Tests & Linting:** PHPUnit, Laravel Pint, `flutter analyze`, and `flutter test` passing
- [ ] **Compiled Mobile Binary:** Generate and test release APK (`flutter build apk --release`)
- [ ] **Database Schema Export:** Export MySQL schema to `database/schema.sql`
- [ ] **Demonstration Video:** Walkthrough of registration, farmer search/detail views, and admin CRUD flows

### 8.2 Senior Thesis Research Roadmap

```text
+-----------------------------------------------------------------------------------+
|                             FUTURE EXPANSION ROADMAP                              |
+-----------------------------------------------------------------------------------+
|  [ Phase 1: Local Offline-First Storage ]                                         |
|  Cache crop guides locally via Hive / SQLite for rural access without internet.   |
+-----------------------------------------------------------------------------------+
                                          |
                                          v
+-----------------------------------------------------------------------------------+
|  [ Phase 2: QR-Code Seed Traceability ]                                           |
|  Integrate camera scanning to verify physical seed packet origin & batch status.  |
+-----------------------------------------------------------------------------------+
                                          |
                                          v
+-----------------------------------------------------------------------------------+
|  [ Phase 3: AI Leaf Disease Classification ]                                      |
|  Deploy TensorFlow Lite models on-device for instant offline disease diagnosis.   |
+-----------------------------------------------------------------------------------+
```

1. **Offline-First Storage Engine:** Add local caching via Hive or SQLite so rural farmers can access crop guides and pest treatments without active mobile data.
2. **Seed Batch QR Traceability:** Integrate QR scanning to verify seed packet provenance and certification status against verified institutional records.
3. **On-Device Computer Vision:** Embed TensorFlow Lite classification models so farmers can photograph affected leaves for instant offline diagnostic guidance.
