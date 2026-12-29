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

> Endpoint manajemen admin (dashboard, CRUD paket, dan klien) akan ditambahkan dan didokumentasikan pada **PHASE 6**.

---

### 3.6 Customer Booking API (`auth:sanctum`, `role:customer`)

#### `POST /api/v1/bookings`
Membuat permintaan booking baru untuk customer yang sedang login. Mendukung header opsional `Idempotency-Key` (1–64 karakter, disarankan UUID).

**Headers:**
- `Authorization: Bearer <TOKEN>`
- `Idempotency-Key: 550e8400-e29b-41d4-a716-446655440000` (opsional)

**Request Body:**
```json
{
  "package_id": 3,
  "bride_name": "Aulia Rahma",
  "groom_name": "Bima Pratama",
  "phone": "0812-3456-7890",
  "event_type": "Pernikahan",
  "event_date": "2027-06-20",
  "event_time": "09:00",
  "venue": "Pendopo Agung",
  "venue_address": "Jl. Malioboro No. 10, Yogyakarta",
  "notes": "Mohon koordinasi H-7"
}
```
> Field `booking_code`, `status`, `price`, `package_price_snapshot`, `user_id`, dan `internal_note` ditolak (`422`) bila dikirim oleh client.

**Response `201 Created`** (`200 OK` bila replay idempotent dengan key & payload identik):
```json
{
  "success": true,
  "message": "Booking berhasil dibuat",
  "data": {
    "id": 1,
    "booking_code": "WSN-20261229-K9M4P2",
    "status": "pending",
    "status_label": "Menunggu Diproses",
    "bride_name": "Aulia Rahma",
    "groom_name": "Bima Pratama",
    "phone": "6281234567890",
    "whatsapp_url": "https://wa.me/6281234567890",
    "event_type": "Pernikahan",
    "event_date": "2027-06-20",
    "event_time": "09:00",
    "venue": "Pendopo Agung",
    "venue_address": "Jl. Malioboro No. 10, Yogyakarta",
    "notes": "Mohon koordinasi H-7",
    "package_id": 3,
    "package_name_snapshot": "Paket Paramita",
    "package_price_snapshot": 2500000,
    "package_features_snapshot": ["MC (Master of Ceremony)", "..."],
    "status_logs": [
      {
        "id": 1,
        "old_status": null,
        "old_status_label": null,
        "new_status": "pending",
        "new_status_label": "Menunggu Diproses",
        "note": "Booking baru dibuat oleh customer",
        "created_at": "2026-12-29T12:15:00+07:00"
      }
    ],
    "created_at": "2026-12-29T12:15:00+07:00",
    "updated_at": "2026-12-29T12:15:00+07:00"
  },
  "meta": null
}
```

**Response `409 Conflict` (Idempotency-Key sama dengan payload berbeda):**
```json
{
  "success": false,
  "message": "Idempotency-Key sudah digunakan dengan payload booking yang berbeda",
  "errors": {},
  "code": "IDEMPOTENCY_CONFLICT"
}
```

---

#### `GET /api/v1/my-bookings`
Mengambil daftar booking milik customer yang sedang login (terurut terbaru, pagination `1..50`, default `12`), tanpa `internal_note`.

**Query Parameters:** `status`, `date_from` (`Y-m-d`), `date_to` (`Y-m-d`), `page`, `per_page`.

---

#### `GET /api/v1/my-bookings/{id}`
Mengambil detail satu booking milik customer yang sedang login. Jika ID bukan milik customer tersebut atau tidak ada, mengembalikan `404 Not Found`.

---

### 3.7 Admin Booking Management API (`auth:sanctum`, `role:admin`)

#### `GET /api/v1/admin/bookings`
Mengambil seluruh daftar booking (termasuk data `customer`, `internal_note`, dan `status_logs`).

**Query Parameters:**
- `search`: mencari berdasarkan `booking_code`, `bride_name`, `groom_name`, `phone`, atau nama/telepon customer.
- `status`: filter enum `BookingStatus`.
- `date_from`, `date_to`: rentang `event_date` (`Y-m-d`).
- `page`, `per_page` (`1..50`, default `15`).

---

#### `GET /api/v1/admin/bookings/{id}`
Mengambil detail booking lengkap untuk admin (`internal_note`, data `customer`, dan `status_logs` beserta `changed_by`).

---

#### `PATCH /api/v1/admin/bookings/{id}/status`
Mengubah status booking sesuai aturan transisi `BookingStatus`, mencatat `booking_status_logs`, opsional menyimpan `internal_note`, serta mengunci tanggal acara saat konfirmasi (`confirmed`).

**Request Body:**
```json
{
  "status": "confirmed",
  "note": "Jadwal tersedia dan telah dikonfirmasi dengan klien",
  "internal_note": "Koordinasi tim 4 orang"
}
```
> Pembatalan dari status `confirmed` ke `cancelled` wajib mengisi `note` (`422` bila kosong).

**Response `409 Conflict` (tanggal acara sudah dikunci booking `confirmed` lain):**
```json
{
  "success": false,
  "message": "Tanggal acara sudah dipesan",
  "errors": {},
  "code": "BOOKING_DATE_CONFLICT"
}
```

**Response `422 Unprocessable Entity`:** jika transisi status tidak diizinkan oleh `BookingStatus` atau catatan pembatalan dari `confirmed` kosong.

---

### 3.8 Admin Dashboard API (`auth:sanctum`, `role:admin`)

#### `GET /api/v1/admin/dashboard`
Mengambil ringkasan statistik agregat langsung dari database, breakdown status booking, 5 booking terbaru, dan 5 acara mendatang (`status = confirmed` dan `event_date >= hari ini` zona `Asia/Jakarta`).

> Endpoint ini tidak menampilkan total pendapatan/keuangan karena MVP belum memiliki tabel pembayaran, serta tidak menyertakan informasi sensitif (`password`, `remember_token`, `internal_note`).

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Ringkasan dashboard admin berhasil diambil",
  "data": {
    "statistics": {
      "total_clients": 12,
      "total_bookings": 18,
      "active_bookings": 16,
      "pending_bookings": 4,
      "contacted_bookings": 3,
      "negotiation_bookings": 2,
      "waiting_confirmation_bookings": 1,
      "confirmed_bookings": 4,
      "completed_bookings": 2,
      "cancelled_bookings": 2,
      "upcoming_events": 4,
      "active_packages": 3
    },
    "status_summary": [
      { "status": "pending", "label": "Menunggu Diproses", "count": 4 }
    ],
    "recent_bookings": [
      {
        "id": 18,
        "booking_code": "WSN-20261229-K9M4P2",
        "bride_name": "Aulia",
        "groom_name": "Bima",
        "couple_name": "Aulia & Bima",
        "event_date": "2027-06-20",
        "package_name_snapshot": "Paket Paramita",
        "package_price_snapshot": 2500000,
        "status": "pending",
        "status_label": "Menunggu Diproses",
        "created_at": "2026-12-29T12:15:00+07:00"
      }
    ],
    "upcoming_events": [
      {
        "id": 15,
        "booking_code": "WSN-20261225-X8R2N1",
        "bride_name": "Nadia",
        "groom_name": "Rizky",
        "couple_name": "Nadia & Rizky",
        "event_date": "2027-01-15",
        "event_time": "09:00",
        "venue": "Pendopo Agung",
        "package_name_snapshot": "Paket Maheswara",
        "status": "confirmed",
        "status_label": "Dikonfirmasi"
      }
    ]
  },
  "meta": null
}
```

---

### 3.9 Admin Package Management API (`auth:sanctum`, `role:admin`)

#### `GET /api/v1/admin/packages`
Menampilkan semua paket non-arsip (termasuk paket nonaktif `is_active = false`) dengan pagination dan eager-loaded `features`.

**Query Parameters:** `search` (nama/slug/deskripsi), `is_active` (`true`/`false`/`1`/`0`), `page`, `per_page` (`1..50`, default `15`).

#### `POST /api/v1/admin/packages`
Membuat paket baru beserta daftar fasilitas dan optional upload gambar (`multipart/form-data` atau string path).

**Aturan Field & Upload:**
- `name`: wajib, string (2–150 karakter). Slug dibuat otomatis dan dijamin unik (`slug-2`, dst.).
- `description`: wajib, string (5–3000 karakter).
- `price`: wajib, **integer** Rupiah positif (`>= 1`; float/string non-digit/boolean ditolak `422`).
- `crew_count`: wajib, **integer** positif (`>= 1`).
- `is_active`: opsional boolean (default `true`).
- `features`: wajib array minimal 1 string fasilitas (diurutkan sebagai `sort_order` 1..N).
- `image`: opsional file gambar (`JPEG`, `PNG`, `WebP`, validasi MIME type, maksimal `5 MB` / `5120 KB`, disimpan pada disk `public/packages`) atau string path/null.

#### `GET /api/v1/admin/packages/{id}`
Menampilkan detail paket admin (`is_active`, `bookings_count`, dan `features` terurut).

#### `PUT / PATCH /api/v1/admin/packages/{id}`
Memperbarui paket dan/atau fasilitasnya di dalam database transaction.
- Untuk update dengan file multipart di Flutter/Dio, gunakan `POST` dengan field `_method=PATCH` (atau `PUT`) agar PHP memproses `UploadedFile` dengan benar.
- Jika gambar baru diupload, gambar lama di disk `public` hanya dihapus **setelah** file baru tersimpan dan transaksi database commit berhasil.
- Perubahan harga atau fasilitas tidak mengubah snapshot paket pada booking yang sudah dibuat sebelumnya.

#### `DELETE /api/v1/admin/packages/{id}`
Menonaktifkan (`is_active = false`) dan mengarsipkan paket dengan `SoftDeletes` (tidak pernah `forceDelete`) agar paket tidak lagi tampil di Public API namun seluruh relasi dan snapshot booking lama tetap aman.

---

### 3.10 Admin Client Management API (`auth:sanctum`, `role:admin`, Read-Only)

#### `GET /api/v1/admin/clients`
Menampilkan daftar pengguna dengan `role = customer` saja (akun `admin` tidak pernah disertakan), terurut terbaru, dengan `total_bookings`, `latest_booking`, dan `latest_booking_at`.

**Query Parameters:**
- `search`: mencari nama, nomor WhatsApp, atau email.
- `date_from` / `date_to` (atau `registered_from` / `registered_to`): rentang tanggal registrasi (`Y-m-d`).
- `page`, `per_page` (`1..50`, default `15`).

#### `GET /api/v1/admin/clients/{id}`
Menampilkan identitas customer, `total_bookings`, `status_summary` (breakdown seluruh 7 status), `latest_booking`, dan daftar riwayat `bookings`. Mengembalikan `404` bila ID tidak ditemukan atau milik akun `admin`. Tidak pernah mengekspos `password`, `remember_token`, atau token akses.

---

### 3.5 Public API (Tanpa Autentikasi)

Seluruh endpoint di bawah dapat diakses oleh aplikasi mobile tanpa token login.

#### `GET /api/v1/settings` (Publik)
Mengambil konfigurasi publik WASANA berdasarkan whitelist `PublicSettingResource::ALLOWED_KEYS`. Secret, password, API key, maupun pengaturan internal tidak pernah dikembalikan.

**Contoh Request:**
```http
GET /api/v1/settings
Accept: application/json
```

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Informasi aplikasi berhasil diambil",
  "data": {
    "business_name": "WASANA Wedding Organizer",
    "tagline": "Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami.",
    "description": null,
    "logo_url": null,
    "is_logo_placeholder": true,
    "whatsapp_display": "0858 6975 7356",
    "whatsapp_number": "6285869757356",
    "whatsapp_url": "https://wa.me/6285869757356",
    "instagram": null,
    "tiktok": null,
    "contact_email": null,
    "contact_address": null,
    "operational_hours": null,
    "operational_timezone": "Asia/Jakarta"
  },
  "meta": null
}
```

---

#### `GET /api/v1/packages` (Publik)
Mengambil daftar seluruh paket aktif (bukan nonaktif dan bukan soft-deleted), diurutkan berdasarkan harga termurah dan ID, lengkap dengan daftar fasilitas terurut (`sort_order`).

**Contoh Request:**
```http
GET /api/v1/packages
Accept: application/json
```

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Data paket berhasil diambil",
  "data": [
    {
      "id": 1,
      "name": "Paket Aruna",
      "slug": "paket-aruna",
      "description": "Paket wedding organizer inti untuk akad maupun resepsi yang tertib, hangat, dan terkoordinasi rapi.",
      "price": 1500000,
      "crew_count": 4,
      "image_url": null,
      "is_placeholder_image": true,
      "features": [
        {
          "id": 1,
          "feature_name": "MC (Master of Ceremony)",
          "sort_order": 1
        }
      ]
    }
  ],
  "meta": null
}
```
> Nilai `price` dan `crew_count` dikirim sebagai **integer** JSON; pemformatan Rupiah (`Rp1.500.000`) dilakukan di sisi tampilan mobile.

---

#### `GET /api/v1/packages/{id}` (Publik)
Mengambil detail satu paket aktif beserta seluruh fasilitasnya sesuai `sort_order`.

**Contoh Request:**
```http
GET /api/v1/packages/1
Accept: application/json
```

**Response `200 OK`:** mengembalikan object paket tunggal pada field `data` dengan struktur yang sama seperti item pada `GET /api/v1/packages` (`meta: null`).

**Response `404 Not Found`** (bila ID tidak ditemukan, paket nonaktif, soft-deleted, atau parameter `{id}` tidak valid):
```json
{
  "success": false,
  "message": "Paket tidak ditemukan",
  "errors": {}
}
```

---

#### `GET /api/v1/gallery` (Publik, Pagination & Filter)
Mengambil daftar dokumentasi galeri yang aktif (`is_active = true`), mendukung filter kategori dan pagination.

**Query Parameters:**
| Parameter | Tipe | Aturan | Default |
|---|---|---|---|
| `category` | `string` | Opsional, maksimal 100 karakter, filter case-insensitive | — |
| `page` | `integer` | Opsional, minimal `1` | `1` |
| `per_page` | `integer` | Opsional, `1` s.d. `50` | `12` |

**Contoh Request:**
```http
GET /api/v1/gallery?category=akad&page=1&per_page=10
Accept: application/json
```

**Response `200 OK`:**
```json
{
  "success": true,
  "message": "Data galeri berhasil diambil",
  "data": [
    {
      "id": 1,
      "title": "[Placeholder] Momen Akad Nikah",
      "description": "Contoh dokumentasi suasana akad nikah yang khidmat (placeholder aset resmi).",
      "category": "Akad",
      "image_url": null,
      "is_placeholder": true,
      "placeholder_note": "Gambar placeholder: dokumentasi acara resmi WASANA belum diunggah.",
      "created_at": "2026-12-29T10:35:00+07:00"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 10,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

**Response `422 Unprocessable Entity`** (misalnya `per_page=0`, `per_page=100`, atau `page=abc`):
```json
{
  "success": false,
  "message": "Data yang dikirim belum valid",
  "errors": {
    "per_page": ["Jumlah data per halaman maksimal 50."]
  }
}
```

---

## 4. Informasi Gambar & Laravel Storage

- Gambar yang disimpan di disk `public` (`backend/storage/app/public/...`) disajikan melalui symlink `backend/public/storage` menggunakan perintah:
  ```bash
  cd backend
  php artisan storage:link
  ```
- Resolusi URL gambar ditangani oleh `PublicMediaUrl::resolve()`:
  - URL eksternal `http://` / `https://` diteruskan apa adanya (`is_placeholder: false`).
  - Path relatif disk `public` (mis. `galleries/foto.jpg`) otomatis dikonversi menjadi `<APP_URL>/storage/galleries/foto.jpg` (`is_placeholder: false`).
  - Nilai placeholder berawalan `placeholder://` atau `null` menghasilkan `image_url: null` dan `is_placeholder: true` (serta `placeholder_note` pada galeri) agar aplikasi Flutter menampilkan komponen placeholder secara eksplisit dan tidak menganggapnya sebagai foto acara asli.
