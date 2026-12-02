# 📡 Smart Agriculture REST API Documentation

**Base URL:** `http://127.0.0.1:8000/api` (or `http://10.0.2.2:8000/api` for Android Emulator)  
**Headers:**
- `Accept: application/json`
- `Content-Type: application/json`
- `Authorization: Bearer <token>` *(Required for Protected Endpoints)*

---

## 🔐 1. Authentication Endpoints

### Register User
- **Endpoint:** `POST /register`
- **Access:** Public *(Always assigns `role: "farmer"`)*
- **Request Body:**
```json
{
  "name": "Hor Tola",
  "email": "tola@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```
- **Response (`201 Created`):**
```json
{
  "status": "success",
  "message": "ចុះឈ្មោះគណនីបានជោគជ័យ",
  "user": {
    "id": 2,
    "name": "Hor Tola",
    "email": "tola@example.com",
    "role": "farmer"
  },
  "token": "1|xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
}
```

### Login
- **Endpoint:** `POST /login`
- **Access:** Public *(Seeded admin: `admin@smartagri.com` / `12345678`)*
- **Request Body:**
```json
{
  "email": "admin@smartagri.com",
  "password": "12345678"
}
```
- **Response (`200 OK`):**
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
  "token": "2|xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
}
```
- **Error (`422 Unprocessable Content`):** Returned when email/password is invalid.

### Logout
- **Endpoint:** `POST /logout`
- **Access:** Protected (`auth:sanctum`)
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "message": "ចាកចេញពីប្រព័ន្ធបានជោគជ័យ"
}
```

---

## 🌱 2. Crop Endpoints

### List All Crops
- **Endpoint:** `GET /crops`
- **Access:** Public
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "data": [
    {
      "id": 1,
      "name_en": "Rice",
      "name_kh": "ស្រូវ",
      "scientific_name": "Oryza sativa",
      "description_kh": "ស្រូវគឺជាដំណាំស្បៀងអាហារចម្បង...",
      "image_url": null,
      "source_name": "Synthetic Sample Data",
      "is_verified": false
    }
  ]
}
```

### Get Crop Details (with Cultivation Guides & Pests/Diseases)
- **Endpoint:** `GET /crops/{id}`
- **Access:** Public
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name_en": "Rice",
    "name_kh": "ស្រូវ",
    "scientific_name": "Oryza sativa",
    "description_kh": "ស្រូវគឺជាដំណាំស្បៀងអាហារចម្បង...",
    "image_url": null,
    "source_name": "Synthetic Sample Data",
    "is_verified": false,
    "cultivation_guides": [
      {
        "id": 1,
        "crop_id": 1,
        "stage_name_kh": "ដំណាក់កាលទី ១៖ ការរៀបចំដី និងជ្រើសរើសពូជ",
        "step_order": 1,
        "instructions_kh": "...",
        "duration_days": 14
      }
    ],
    "pests_diseases": [
      {
        "id": 1,
        "crop_id": 1,
        "name_kh": "មមាចត្នោត (Brown Planthopper)",
        "type": "pest",
        "symptoms_kh": "...",
        "prevention_kh": "...",
        "treatment_kh": "..."
      }
    ]
  }
}
```
- **Error (`404 Not Found`):**
```json
{
  "status": "error",
  "message": "រកមិនឃើញព័ត៌មានដំណាំនេះទេ"
}
```

### Create Crop
- **Endpoint:** `POST /crops`
- **Access:** Protected (`auth:sanctum`, **Admin only**)
- **Request Body:**
```json
{
  "name_en": "Corn",
  "name_kh": "ពោត",
  "scientific_name": "Zea mays",
  "description_kh": "ដំណាំពោត...",
  "image_url": null,
  "source_name": "Synthetic Sample Data",
  "is_verified": false
}
```
- **Responses:** `201 Created`, `401 Unauthorized` (no token), `403 Forbidden` (non-admin), `422 Unprocessable Content` (validation error).

### Update Crop
- **Endpoint:** `PUT /crops/{id}`
- **Access:** Protected (`auth:sanctum`, **Admin only**)
- **Request Body:** Same fields as Create (`name_en`, `name_kh`, and `description_kh` are validated with `sometimes|required`).
- **Responses:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Content`.

### Delete Crop
- **Endpoint:** `DELETE /crops/{id}`
- **Access:** Protected (`auth:sanctum`, **Admin only**)
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "message": "លុបព័ត៌មានដំណាំបានជោគជ័យ"
}
```
- **Errors:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`.

```
- **Response (`201 Created`):**
```json
{
  "status": "success",
  "message": "ចុះឈ្មោះគណនីបានជោគជ័យ",
  "user": {
    "id": 2,
    "name": "Hor Tola",
    "email": "tola@example.com",
    "role": "farmer"
  },
  "token": "1|xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
}
```

### Login
- **Endpoint:** `POST /login`
- **Access:** Public *(Seeded admin: `admin@smartagri.com` / `12345678`)*
- **Request Body:**
```json
{
  "email": "admin@smartagri.com",
  "password": "12345678"
}
```
- **Response (`200 OK`):**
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
  "token": "2|xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
}
```
- **Error (`422 Unprocessable Content`):** Returned when email/password is invalid.

### Logout
- **Endpoint:** `POST /logout`
- **Access:** Protected (`auth:sanctum`)
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "message": "ចាកចេញពីប្រព័ន្ធបានជោគជ័យ"
}
```

---

## 🌱 2. Crop Endpoints

### List All Crops
- **Endpoint:** `GET /crops`
- **Access:** Public
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "data": [
    {
      "id": 1,
      "name_en": "Rice",
      "name_kh": "ស្រូវ",
      "scientific_name": "Oryza sativa",
      "description_kh": "ស្រូវគឺជាដំណាំស្បៀងអាហារចម្បង...",
      "image_url": null,
      "source_name": "Synthetic Sample Data",
      "is_verified": false
    }
  ]
}
```

### Get Crop Details (with Cultivation Guides & Pests/Diseases)
- **Endpoint:** `GET /crops/{id}`
- **Access:** Public
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name_en": "Rice",
    "name_kh": "ស្រូវ",
    "scientific_name": "Oryza sativa",
    "description_kh": "ស្រូវគឺជាដំណាំស្បៀងអាហារចម្បង...",
    "image_url": null,
    "source_name": "Synthetic Sample Data",
    "is_verified": false,
    "cultivation_guides": [
      {
        "id": 1,
        "crop_id": 1,
        "stage_name_kh": "ដំណាក់កាលទី ១៖ ការរៀបចំដី និងជ្រើសរើសពូជ",
        "step_order": 1,
        "instructions_kh": "...",
        "duration_days": 14
      }
    ],
    "pests_diseases": [
      {
        "id": 1,
        "crop_id": 1,
        "name_kh": "មមាចត្នោត (Brown Planthopper)",
        "type": "pest",
        "symptoms_kh": "...",
        "prevention_kh": "...",
        "treatment_kh": "..."
      }
    ]
  }
}
```
- **Error (`404 Not Found`):**
```json
{
  "status": "error",
  "message": "រកមិនឃើញព័ត៌មានដំណាំនេះទេ"
}
```

### Create Crop
- **Endpoint:** `POST /crops`
- **Access:** Protected (`auth:sanctum`, **Admin only**)
- **Request Body:**
```json
{
  "name_en": "Corn",
  "name_kh": "ពោត",
  "scientific_name": "Zea mays",
  "description_kh": "ដំណាំពោត...",
  "image_url": null,
  "source_name": "Synthetic Sample Data",
  "is_verified": false
}
```
- **Responses:** `201 Created`, `401 Unauthorized` (no token), `403 Forbidden` (non-admin), `422 Unprocessable Content` (validation error).

### Update Crop
- **Endpoint:** `PUT /crops/{id}`
- **Access:** Protected (`auth:sanctum`, **Admin only**)
- **Request Body:** Same fields as Create (`name_en`, `name_kh`, and `description_kh` are validated with `sometimes|required`).
- **Responses:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Content`.

### Delete Crop
- **Endpoint:** `DELETE /crops/{id}`
- **Access:** Protected (`auth:sanctum`, **Admin only**)
- **Response (`200 OK`):**
```json
{
  "status": "success",
  "message": "លុបព័ត៌មានដំណាំបានជោគជ័យ"
}
```
- **Errors:** `401 Unauthorized`, `403 Forbidden`, `404 Not Found`.