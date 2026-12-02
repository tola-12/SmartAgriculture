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
- **Access:** Public
- **Request Body:**
```json
{
  "name": "Hor Tola",
  "email": "tola@example.com",
  "password": "password123",
  "password_confirmation": "password123",
  "role": "farmer"
}