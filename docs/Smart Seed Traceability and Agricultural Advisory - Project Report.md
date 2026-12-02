Smart Seed Traceability and Agricultural Advisory System (Smart Agri)
Comprehensive Project Report & Technical Architecture
1. Project Overview & Institutional Header
Project Title: Smart Seed Traceability and Agricultural Advisory System (Smart Agri)
Document Type: Technical Project Report & Senior Thesis Architectural Foundation
Academic Course: Mobile Application Development (Year 4, Semester 1, Academic Year 2026–2027)
Institution: National University of Battambang (NUBB) — Faculty of Science and Technology, Department of Information Technology
Author / Lead Developer: Hor Tola (ហោ តុលា) — GitHub: tola-12
Course Instructor & Advisor: Mr. Ang Sophea (angsophea@gmail.com)
Publication Date: December 2026


2. Executive Summary & Problem Statement
Agricultural Background & Local Challenges
Agriculture forms the backbone of the economy in the Battambang region of northwestern Cambodia. Despite rapid technological modernization, localized smallholder farmers face severe structural and information barriers:

Fragmented Knowledge Access: Agricultural extension advice is widely scattered across physical flyers, informal social media channels, and unverified third-party groups. Comprehensive step-by-step guides written in native Khmer are rarely localized for specific regional crop varieties.
Delayed Disease & Pest Identification: Crop losses remain high due to delayed diagnosis of endemic pests and pathochemical diseases. Farmers lack a direct, structured catalog specifying symptoms, preventive measures, and targeted treatment workflows.
Lack of Data Transparency: The local market suffers from unverified seed distribution. Farmers frequently acquire low-yield or disease-vulnerable seeds without verification of origin, purity, or institutional backing.
Project Objectives
The Smart Agri initiative delivers a robust, cross-platform mobile solution connected to a centralized backend API. The system provides:

Bilingual Advisory Support: Seamless access to crop cultivation guidelines in native Khmer (km) alongside international English (en) nomenclature.
Comprehensive Agronomic Knowledge Base: Step-by-step stage management (durations, soil preparation, irrigation schedules) paired with actionable pest and disease mitigation workflows.
Verified Data Governance: Role-based access control (RBAC) allowing institutional administrators to register verified crops and seed sources while giving farmers localized access to data.
Scalable Architectural Foundation: High-performance, production-ready full-stack architecture built to support future offline synchronization, IoT integration, and QR-based seed batch supply chain validation.


3. System Architecture & Technology Stack
Architectural Overview
Smart Agri relies on a decoupled Client-Server model. The client layer handles presentation logic and local view state, communicating with a RESTful backend API over secure HTTPS protocols using JSON data formats.

+-----------------------------------------------------------------------------------+

|                            MOBILE CLIENT (Flutter App)                            |
|---|
+-----------------------------------------------------------------------------------+
                                         |
                                (REST API via HTTP/Dio)
                                         v
+-----------------------------------------------------------------------------------+
|                             BACKEND SERVER (Laravel 12)                           |
|  [ Sanctum Middleware ] <---> [ API Controllers ] <---> [ Eloquent ORM / Models ] |
+-----------------------------------------------------------------------------------+
                                         |
                                   (SQL Queries)
                                         v
+-----------------------------------------------------------------------------------+
|                            DATABASE (MySQL 8.4 Server)                            |
|             `users`  |  `crops`  |  `cultivation_guides`  |  `pests_diseases`     |
+-----------------------------------------------------------------------------------+
1. Mobile Client Execution Pipeline (MVVM + Repository Pattern)
View Layer (UI): Declarative Flutter widgets responsible solely for rendering state and dispatching user interaction events.
ViewModel Layer (State Management): Built on ChangeNotifier and provided via Provider. Intercepts events, triggers data fetching, holds application state, and notifies listeners to repaint UI components.
Repository Layer: Enforces clean separation by converting raw backend JSON payloads into domain objects. Converts Network exceptions from Dio into clear user messages.
Service Layer: Custom HTTP client powered by Dio. Handles dynamic base-URL routing based on the target execution engine:
Android Emulator: Resolves API base host to http://10.0.2.2:8000/api
iOS Simulator / Desktop: Resolves API base host to http://127.0.0.1:8000/api
Production: Resolves to remote SSL endpoint host.
2. Backend API Architecture (Laravel 12)
Restricting controller actions through Laravel Sanctum bearer token verification.
Executing relational queries through Eloquent ORM with eager loading (with(['cultivationGuides', 'pestsDiseases'])) to resolve N+1 query performance bottlenecks.
Technology Stack Summary Table
Architectural Layer
Technology / Framework
Version / Package
Primary Technical Role
Mobile Frontend
Flutter SDK
Dart 3.14 / Flutter 3.x
Cross-platform UI compilation for Android & iOS
State Management
Provider
provider: ^6.1.2
Dependency injection & reactive ViewModel state management
HTTP & Routing
Dio & GoRouter
dio: ^5.4.3 / go_router: ^14.0.0
Network layer, request interception, and declarative routing
Storage & Tokens
Shared Preferences
shared_preferences: ^2.2.3
Local storage for Sanctum session tokens & user roles
Backend Framework
Laravel Framework
v12.x (PHP 8.3)
RESTful API backend, authentication, and data logic
Authentication
Laravel Sanctum
Native API Tokens
Token-based HTTP authentication for protected actions
Database Engine
MySQL Server
v8.4 Enterprise/Community
Relational data persistence with foreign key constraints
Dev Environment
ServBay / TablePlus
macOS Stack / v5.x
Local PHP/MySQL orchestration & GUI database management
Code Code Formatting
Laravel Pint
Standard PSR-12
Automated code style formatting for PHP codebases
Version Control
Git & GitHub
Remote Repository
Source control management under account tola-12



4. Database Design & Relational Schema
The underlying MySQL database smart_agriculture uses normalized relational structures with cascading foreign keys to maintain data integrity across nested guides and disease catalogs.

  +------------------+         +-----------------------+         +------------------------+
  |      users       |         |         crops         |         |   cultivation_guides   |
  +------------------+         +-----------------------+         +------------------------+
  | PK  id           |         | PK  id                |----<    | PK  id                 |
  |     name         |         |     name_en           |         | FK  crop_id            |
  |     email        |         |     name_kh           |         |     stage_name_kh      |
  |     password     |         |     scientific_name   |         |     step_order         |
  |     role         |         |     description_kh    |         |     instructions_kh    |
  |     created_at   |         |     image_url         |         |     duration_days      |
  |     updated_at   |         |     source_name       |         +------------------------+
  +------------------+         |     is_verified       |
                               |     created_at        |         +------------------------+
                               |     updated_at        |         |     pests_diseases     |
                               +-----------------------+         +------------------------+
                                           |                     | PK  id                 |
                                           +--------------------<| FK  crop_id            |
                                                                 |     name_kh            |
                                                                 |     type               |
                                                                 |     symptoms_kh        |
                                                                 |     prevention_kh      |
                                                                 |     treatment_kh       |
                                                                 +------------------------+
Detailed Entity Specifications
1. Table: users
Stores user profile information, authentication credentials, and system roles.

id: Big unsigned integer, Primary Key, Auto-Increment.
name: String (255), user display name.
email: String (255), Unique index, authentication username.
password: String (255), Bcrypt encrypted hash.
role: Enum ('farmer', 'admin'), Default: 'farmer'. Controls admin operational access.
created_at / updated_at: Timestamp, nullable.
2. Table: crops
Stores central crop master data, native naming, verification badges, and source details.

id: Big unsigned integer, Primary Key, Auto-Increment.
name_en: String (255), English common name.
name_kh: String (255), Khmer language name.
scientific_name: String (255), Nullable, botanical taxonomy name.
description_kh: Text, localized crop description and soil requirements.
image_url: String (2048), Nullable, asset URI or network location.
source_name: String (255), Default: 'Synthetic Sample Data', institutional provenance data.
is_verified: Boolean, Default: false. Status flag for validated seed data.
created_at / updated_at: Timestamp, nullable.
3. Table: cultivation_guides
Stores sequential stage-by-stage instructions for crop cultivation.

id: Big unsigned integer, Primary Key, Auto-Increment.
crop_id: Big unsigned integer, Foreign Key -> crops(id) on delete CASCADE.
stage_name_kh: String (255), localized stage header (e.g., 'ការរៀបចំដី' - Soil Preparation).
step_order: Integer, controls execution sequence order.
instructions_kh: Text, detailed actionable guide for the stage.
duration_days: Integer, Nullable, expected timeline for stage completion.
created_at / updated_at: Timestamp, nullable.
4. Table: pests_diseases
Stores biological threats, symptoms, and localized mitigation strategies.

id: Big unsigned integer, Primary Key, Auto-Increment.
crop_id: Big unsigned integer, Foreign Key -> crops(id) on delete CASCADE.
name_kh: String (255), Khmer disease or pest identifier.
type: Enum ('pest', 'disease'), categorizes threat vector.
symptoms_kh: Text, observable symptoms on stems, leaves, or roots.
prevention_kh: Text, preventive management practices.
treatment_kh: Text, chemical, organic, or cultural treatment methods.
created_at / updated_at: Timestamp, nullable.


5. RESTful API Specification
Standard Request Headers
Accept: application/json
Content-Type: application/json
Authorization: Bearer <sanctum_api_token> # Required for protected routes
API Endpoint Summary Table
HTTP Method
API Endpoint
Access Level
Controller Method
Functional Purpose
 POST
 /api/register
 Public
AuthController@register
Register a new user (farmer / admin), returns Sanctum token
 POST
 /api/login
 Public
AuthController@login
Authenticate credentials, issue new Sanctum bearer token
 POST
 /api/logout
 Protected
AuthController@logout
Revoke active access token from current session
 GET
 /api/crops
 Public
CropController@index
Fetch list of all crops
 GET
 /api/crops/{id}
 Public
CropController@show
Fetch single crop with dynamic nested guides & pests
 POST
 /api/crops
 Protected (Admin)
CropController@store
Store new crop record with relational data
 PUT
 /api/crops/{id}
 Protected (Admin)
CropController@update
Update existing crop details and structural entries
 DELETE
 /api/crops/{id}
 Protected (Admin)
CropController@destroy
Cascading delete of crop master and child records

Sample API Request & Response Payloads
1. Authenticate User (POST /api/login)
Request Body:

{
  "email": "admin@smartagri.com",
  "password": "Password123!"
}

Response Payload (200 OK):

{
  "status": "success",
  "message": "User authenticated successfully",
  "data": {
    "token": "1|qX8zL90kPwM2VnRt7YuI3O4p5A6s7D8f9G0h1J2k",
    "user": {
      "id": 1,
      "name": "Hor Tola System Admin",
      "email": "admin@smartagri.com",
      "role": "admin",
      "created_at": "2026-12-01T08:00:00.000000Z"
    }
  }
}
2. Retrieve Detailed Crop Entity (GET /api/crops/1)
Response Payload (200 OK):

{
  "id": 1,
  "name_en": "Rice",
  "name_kh": "ស្រូវ",
  "scientific_name": "Oryza sativa",
  "description_kh": "ដំណាំស្រូវគឺជាដំណាំស្បៀងចម្បងក្នុងប្រទេសកម្ពុជា ដែលទាមទារការថែទាំលើទឹក និងជីជាតិដីឲ្យបានត្រឹមត្រូវ។",
  "image_url": "https://storage.smartagri.com/crops/rice.png",
  "source_name": "Battambang Agricultural Research Center",
  "is_verified": true,
  "cultivation_guides": [
    {
      "id": 101,
      "crop_id": 1,
      "stage_name_kh": "ការរៀបចំដី និងពូជ",
      "step_order": 1,
      "instructions_kh": "ភ្ជួរដីចំនួន ២ លើក និងហាលដីរយៈពេល ៧-១០ ថ្ងៃ ដើម្បីបំបាត់មេរោគ និងស្មៅចង្រៃ។",
      "duration_days": 10
    }
  ],
  "pests_diseases": [
    {
      "id": 201,
      "crop_id": 1,
      "name_kh": "ជំងឺក្រៀមស្លឹក (Bacterial Leaf Blight)",
      "type": "disease",
      "symptoms_kh": "ស្លឹកមានស្នាមក្រៀមពណ៌លឿងតាមបណ្តោយទ្រនុងស្លឹក រួចប្រែជាពណ៌ប្រផេះ។",
      "prevention_kh": "ប្រើប្រាស់ពូជធន់ និងជៀសវាងការប្រើប្រាស់ជីអាសូត (N) ហួសកម្រិត។",
      "treatment_kh": "បាញ់ថ្នាំការពារជំងឺផ្សិត ឬបាក់តេរី Copper Hydroxide តាមកម្រិតកំណត់។"
    }
  ]
}


6. Mobile Application Architecture (Flutter MVVM)
Directory Code Structure
lib/
├── main.dart                   # Entry point initializing MultiProvider & GoRouter
├── models/                     # Strongly-typed data models with JSON serialization
│   ├── user_model.dart
│   ├── crop_model.dart
│   ├── cultivation_guide.dart
│   └── pest_disease.dart
├── services/                   # Raw Network client & local storage abstraction
│   ├── api_service.dart        # Dio client with base routing configuration
│   └── storage_service.dart    # SharedPreferences session wrapper
├── repositories/               # Repository pattern encapsulating API transformations
│   ├── auth_repository.dart
│   └── crop_repository.dart
├── viewmodels/                 # Business logic and UI state management
│   ├── auth_viewmodel.dart
│   └── crop_viewmodel.dart
└── views/                      # UI Components and Screen Layouts
    ├── crop_list_screen.dart   # Main dashboard with search filter
    ├── crop_detail_screen.dart # Detailed nested view with verification status
    ├── crop_form_screen.dart   # Unified Create/Edit form for admins
    └── login_screen.dart       # Authentication portal for users & admins
Screen-by-Screen Functional Architecture
1. CropListScreen (/)
Bilingual Dynamic Search: Real-time client-side search bar filtering records dynamically against both name_kh and name_en.
State Operations: Integrated pull-to-refresh (RefreshIndicator) alongside direct retry mechanisms for low-connectivity environments.
Role-Based UI Controls: Reads authorization state from AuthViewModel. Non-authenticated users see a "Login" action button in the App Bar. Admin users unlock a Floating Action Button (+ បន្ថែមដំណាំ) to launch the creation form.
2. CropDetailScreen (/crop-detail)
Deep Data Fetching: Automatically triggers getCropDetail(id) upon entry to populate the target entity with child relations.
Data Verification Display: Highlights source authenticity using colored UI badges:
Green Badge (Verified Institutional Data): Displayed when is_verified == true.
Neutral Badge (Synthetic Sample Data): Displayed when default fallback dataset is active.
Agronomic Content Presentation: Shows structured cards for cultivation stages alongside detailed threat entries for pests and diseases (displaying symptoms, prevention, and treatment).
Admin Control Actions: Admins can edit records via CropFormScreen or execute cascading deletions using modal confirmation dialogs (AlertDialog).
3. CropFormScreen (/add-crop & /edit-crop)
Form Validation: Form handling managed through GlobalKey<FormState> to enforce rules on required Khmer titles and scientific syntax.
Unified State Form: Operates seamlessly in both Create and Update modes. Switches dynamically based on whether a target Crop object is passed into the route state.
Interactive Controls: Includes a visual toggle switch for verification status (is_verified) and dynamically converts empty string inputs to null to ensure API safety.
4. LoginScreen (/login)
Multi-Mode Authentication: Single screen toggles between user Registration and Login modes.
Role Management: Features an interactive selector allowing users to choose between farmer and admin access levels during registration.
Session Management: Stores authentication tokens securely using SharedPreferences, maintaining authenticated sessions across app restarts.


7. Quality Assurance, Testing & Technical Challenges Resolved
Testing Strategy & Quality Metrics
Static Analysis & Linting: Passed code analysis with flutter analyze, maintaining clean execution with zero compiler warnings.
Backend Style Compliance: Formatted backend code using Laravel Pint (./vendor/bin/pint), standardizing visual styling and formatting to meet PSR-12 requirements.
Widget Testing: Executed core Smoke Tests (flutter test) verifying component rendering, state changes, and form validation flows.
Production Build Verification: Compiled and validated release binaries using flutter build apk --release, ensuring smooth deployment without resource leaks.
Engineering Challenges & Fixes
+-----------------------------------------------------------------------------------+
|                            TECHNICAL ISSUES RESOLVED                              |
+-----------------------------------------------------------------------------------+
| 1. SQL 500 Column Constraints                                                     |
|    Issue: Sending empty form strings crashed non-nullable fields on backend.        |
|    Fix:   Mapped empty inputs to null in CropController before persistence.       |
+-----------------------------------------------------------------------------------+
| 2. Eloquent Model Name Mismatch                                                   |
|    Issue: Default snake_case resolved `PestDisease` to invalid `pest_diseases`.   |
|    Fix:   Explicitly defined protected $table = 'pests_diseases' in model.        |
+-----------------------------------------------------------------------------------+
| 3. Architecture Refactoring                                                       |
|    Issue: Direct Dio integration in ViewModels caused redundant network code.     |
|    Fix:   Extracted networking into dedicated ApiService & Repository layers.     |
+-----------------------------------------------------------------------------------+


8. Project Deliverables & Future Expansion Roadmap
Project Submission Checklist
Source Code Repository: GitHub Repository access configured for advisor review (angsophea@gmail.com).
Compiled Mobile Binary: Android Release APK artifact (app-release.apk) generated and tested.
Database Schema Export: Raw structural SQL database export saved (database/schema.sql).
API Documentation: Comprehensive API Specification document compiled (docs/API_Documentation.md).
Demonstration Video: Video walkthrough showcasing registration flows, admin CRUD operations, and search features.
Senior Thesis Research Roadmap
+-----------------------------------------------------------------------------------+
|                             FUTURE EXPANSION ROADMAP                              |
+-----------------------------------------------------------------------------------+
|  [ Phase 1: Local Offline-First Storage ]                                        |
|  Implement local caching via Hive / SQLite to allow offline access for farmers.   |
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
|  Deploy TensorFlow Lite models directly on-device for instant offline diagnosis.   |
+-----------------------------------------------------------------------------------+

Offline-First Storage Engine: Implement a local database layer using Hive or SQLite. This will automatically cache crop guides on the user's device, ensuring rural farmers retain access to critical information even without active cell coverage.
Cryptographic Seed Traceability: Integrate QR code scanning into the mobile app. Scanning physical seed packages will check their serial numbers against a blockchain-verified ledger, protecting farmers from counterfeit agricultural inputs.
On-Device Computer Vision: Integrate embedded TensorFlow Lite ML models directly into the mobile application. This will allow farmers to take photos of damaged leaves and receive instant, offline diagnostic feedback and treatment suggestions.

