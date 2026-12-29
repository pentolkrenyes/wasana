# REST API Documentation — WASANA Mobile

Dokumen ini mendokumentasikan kontrak REST API aktual yang sudah diimplementasikan pada backend Laravel **WASANA Mobile** (`prefix: /api/v1`).

---

## 1. Base URL & Header Standar

| Environment | Base URL |
|---|---|
| Lokal (Server PC / Postman) | `http://127.0.0.1:8000/api/v1` |
| Android Emulator | `http://10.0.2.2:8000/api/v1` |
| iOS Simulator | `http://127.0.0.1:8000/api/v1` |
| Perangkat Fisik (LAN) | `http://<IP-LAN-PC>:8000/api/v1` |
| Production | `https://<domain-api>/api/v1` |

Header yang direkomendasikan untuk semua request:
- `Accept: application/json`
- `Content-Type: application/json`
- `Authorization: Bearer <ACCESS_TOKEN>` (untuk endpoint terautentikasi)

---

## 2. Format Response Standar

### Sukses
```json
{
  "success": true,
  "message": "Pesan sukses",
  "data": {},
  "meta": null
}
```

### Validasi Gagal (`422 Unprocessable Entity`)
```json
{
  "success": false,
  "message": "Data yang dikirim belum valid",
  "errors": {
    "phone": ["Format nomor WhatsApp tidak valid."]
  }
}
```

### Error Umum (`401`, `403`, `404`, `429`, `500`)
```json
{
  "success": false,
  "message": "Deskripsi error yang aman untuk pengguna",
  "errors": {}
}
```

---

## 3. Daftar Endpoint Terimplementasi

### 3.1 Health Check

#### `GET /api/v1/health` (Publik)
Memeriksa kesiapan service API dan zona waktu server.

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "WASANA API berjalan normal",
  "data": {
    "service": "WASANA API",
    "status": "ok",
    "timezone": "Asia/Jakarta",
    "timestamp": "2026-12-29T10:50:00+07:00"
  },
  "meta": null
}
```

---

### 3.2 Autentikasi & Manajemen Token (Sanctum)

#### `POST /api/v1/register` (Publik, Rate Limit: 5/menit per IP)
Registrasi akun baru dengan role otomatis `customer` (server-side).

**Request Body:**
```json
{
  "name": "Aulia Putri",
  "phone": "0812-3456-7890",
  "email": "aulia@example.com",
  "password": "SecretPass123",
  "password_confirmation": "SecretPass123",
  "device_name": "Pixel 8"
}
```
Aturan validasi:
- `name`: wajib, string, 2–120 karakter.
- `phone`: wajib, dinormalisasi ke `628...` (`^628[0-9]{7,13}$`), unik.
- `email`: opsional (`nullable`), format email valid, unik.
- `password`: wajib, minimal 8 karakter, mengandung huruf & angka, harus cocok dengan `password_confirmation`.
- `role`: **dilarang** dikirim oleh client (`prohibited`, menghasilkan `422` jika dikirim).
- `device_name`: opsional, maksimal 100 karakter.

**Response `201 Created`:**
```json
{
  "success": true,
  "message": "Registrasi berhasil",
  "data": {
    "user": {
      "id": 1,
      "name": "Aulia Putri",
      "phone": "6281234567890",
      "email": "aulia@example.com",
      "role": "customer",
      "role_label": "Calon Pengantin",
      "created_at": "2026-12-29T10:50:00+07:00",
      "updated_at": "2026-12-29T10:50:00+07:00"
    },
    "token": "1|plainTextSanctumToken...",
    "token_type": "Bearer",
    "expires_at": "2027-01-28T10:50:00+07:00"
  },
  "meta": null
}
```

---

#### `POST /api/v1/login` (Publik, Rate Limit: 5/menit per identifier+IP, 20/menit per IP)
Login untuk `customer` dan `admin` menggunakan nomor WhatsApp atau email.

**Request Body:**
```json
{
  "identifier": "081234567890",
  "password": "SecretPass123",
  "device_name": "mobile-app"
}
```

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "user": {
      "id": 1,
      "name": "Aulia Putri",
      "phone": "6281234567890",
      "email": "aulia@example.com",
      "role": "customer",
      "role_label": "Calon Pengantin",
      "created_at": "2026-12-29T10:50:00+07:00",
      "updated_at": "2026-12-29T10:50:00+07:00"
    },
    "token": "2|plainTextSanctumToken...",
    "token_type": "Bearer",
    "expires_at": "2027-01-28T10:50:00+07:00"
  },
  "meta": null
}
```

**Response `401 Unauthorized` (kredensial salah / akun tidak ditemukan):**
```json
{
  "success": false,
  "message": "Email/WhatsApp atau password tidak valid",
  "errors": {}
}
```

**Response `429 Too Many Requests`:**
```json
{
  "success": false,
  "message": "Terlalu banyak percobaan, silakan coba lagi nanti.",
  "errors": {}
}
```

---

#### `POST /api/v1/logout` (Auth: `admin` / `customer`)
Mencabut access token Sanctum yang sedang digunakan pada request ini.

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Logout berhasil",
  "data": null,
  "meta": null
}
```

---

#### `POST /api/v1/logout-all` (Auth: `admin` / `customer`)
Mencabut seluruh access token aktif milik pengguna yang sedang login.

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Seluruh sesi token berhasil dicabut",
  "data": null,
  "meta": null
}
```

---

### 3.3 Profil & Password

#### `GET /api/v1/profile` (Auth: `admin` / `customer`)
Mengambil profil pengguna yang sedang terautentikasi.

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Profil berhasil diambil",
  "data": {
    "user": {
      "id": 1,
      "name": "Aulia Putri",
      "phone": "6281234567890",
      "email": "aulia@example.com",
      "role": "customer",
      "role_label": "Calon Pengantin",
      "created_at": "2026-12-29T10:50:00+07:00",
      "updated_at": "2026-12-29T10:50:00+07:00"
    }
  },
  "meta": null
}
```

---

#### `PUT /api/v1/profile` (Auth: `admin` / `customer`)
Memperbarui nama, nomor WhatsApp, dan email milik pengguna yang sedang login. Field `role` dilarang diubah (`prohibited`).

**Request Body:**
```json
{
  "name": "Aulia Putri",
  "phone": "0812-9999-0000",
  "email": "aulia.baru@example.com"
}
```

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Profil berhasil diperbarui",
  "data": {
    "user": {
      "id": 1,
      "name": "Aulia Putri",
      "phone": "6281299990000",
      "email": "aulia.baru@example.com",
      "role": "customer",
      "role_label": "Calon Pengantin",
      "created_at": "2026-12-29T10:50:00+07:00",
      "updated_at": "2026-12-29T10:52:00+07:00"
    }
  },
  "meta": null
}
```

---

#### `POST /api/v1/change-password` (Auth: `admin` / `customer`, Rate Limit: 5/menit)
*(Alias kompatibilitas sesuai `AGENTS.md`: `PUT /api/v1/profile/password`)*

Mengubah password pengguna setelah memverifikasi password lama, dan mencabut seluruh token perangkat lain.

**Request Body:**
```json
{
  "current_password": "SecretPass123",
  "password": "NewSecretPass456",
  "password_confirmation": "NewSecretPass456"
}
```

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Password berhasil diperbarui",
  "data": null,
  "meta": null
}
```

---

### 3.4 Verifikasi Akses Admin

#### `GET /api/v1/admin/auth-check` (Auth: `admin` only)
Memverifikasi token dan hak akses role `admin`. Mengembalikan `401` bila tanpa token dan `403` bila diakses oleh role `customer`.

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Akses admin terverifikasi",
  "data": {
    "user": {
      "id": 2,
      "name": "Admin WASANA",
      "phone": "6285869757356",
      "email": "admin@wasana.local",
      "role": "admin",
      "role_label": "Admin",
      "created_at": "2026-12-29T10:00:00+07:00",
      "updated_at": "2026-12-29T10:00:00+07:00"
    }
  },
  "meta": null
}
```

> Endpoint publik (packages, gallery, settings), booking customer, serta dashboard/manajemen admin akan ditambahkan dan didokumentasikan pada **PHASE 4 – PHASE 6**.
