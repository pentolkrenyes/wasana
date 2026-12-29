# Database Design & Data Dictionary — WASANA Mobile

Dokumen ini menjelaskan struktur database MySQL (`utf8mb4_unicode_ci`) untuk backend Laravel **WASANA Mobile**, termasuk relasi antar tabel, aturan integritas, strategi snapshot booking, dan mekanisme seeding aman.

---

## 1. Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    users ||--o{ bookings : creates
    users ||--o{ booking_status_logs : changes
    packages ||--o{ package_features : has
    packages ||--o{ bookings : selected_for
    bookings ||--o{ booking_status_logs : logs

    users {
        bigint id PK
        string name
        string phone UK
        string email UK "nullable"
        timestamp email_verified_at "nullable"
        string password
        string role "admin | customer"
        timestamps created_updated
    }

    packages {
        bigint id PK
        string name
        string slug UK
        text description "nullable"
        bigint price "unsigned integer rupiah"
        int crew_count "unsigned"
        string image "nullable"
        boolean is_active
        timestamps created_updated
        timestamp deleted_at "soft delete"
    }

    package_features {
        bigint id PK
        bigint package_id FK
        string feature_name
        int sort_order "unsigned"
        timestamps created_updated
    }

    bookings {
        bigint id PK
        string booking_code UK
        string idempotency_key "nullable"
        string idempotency_hash "nullable"
        bigint user_id FK
        bigint package_id FK
        string bride_name
        string groom_name
        string phone
        string event_type
        date event_date
        time event_time
        string venue
        text venue_address
        text notes "nullable"
        text internal_note "nullable"
        string package_name_snapshot
        bigint package_price_snapshot "unsigned integer rupiah"
        json package_features_snapshot
        string status
        date confirmed_event_date UK "nullable"
        timestamps created_updated
    }

    booking_status_logs {
        bigint id PK
        bigint booking_id FK
        bigint changed_by FK "nullable"
        string old_status "nullable"
        string new_status
        text note "nullable"
        timestamps created_updated
    }

    galleries {
        bigint id PK
        string title
        text description "nullable"
        string category "nullable"
        string image
        boolean is_active
        timestamps created_updated
    }

    app_settings {
        bigint id PK
        string setting_key UK
        text setting_value "nullable"
        timestamps created_updated
    }
```

---

## 2. Data Dictionary

### 2.1 `users`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID pengguna |
| `name` | `VARCHAR(255)` | Not Null | Nama lengkap |
| `phone` | `VARCHAR(20)` | Unique, Not Null | Nomor WhatsApp ternormalisasi (`628...`) |
| `email` | `VARCHAR(255)` | Nullable, Unique | Email opsional |
| `email_verified_at` | `TIMESTAMP` | Nullable | Waktu verifikasi email (opsional) |
| `password` | `VARCHAR(255)` | Not Null | Hash password (`bcrypt`, disembunyikan di model) |
| `role` | `VARCHAR(20)` | Index, Default `customer` | `admin` atau `customer` |
| `remember_token` | `VARCHAR(100)` | Nullable | Token remember Laravel |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp `Asia/Jakarta` |

### 2.2 `packages`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID paket |
| `name` | `VARCHAR(255)` | Not Null | Nama paket (mis. `Paket Aruna`) |
| `slug` | `VARCHAR(255)` | Unique, Not Null | Slug unik URL/seeder |
| `description` | `TEXT` | Nullable | Deskripsi singkat paket |
| `price` | `BIGINT UNSIGNED` | Not Null | Harga awal dalam integer Rupiah (tanpa float) |
| `crew_count` | `INT UNSIGNED` | Not Null | Jumlah crew (`4`, `5`, `6`, dst.) |
| `image` | `VARCHAR(255)` | Nullable | Path/URL gambar paket |
| `is_active` | `BOOLEAN` | Index, Default `true` | Hanya paket aktif yang dapat dipilih customer |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp |
| `deleted_at` | `TIMESTAMP` | Nullable (Soft Delete) | Arsip paket agar tidak merusak histori booking |

### 2.3 `package_features`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID fasilitas |
| `package_id` | `BIGINT UNSIGNED` | FK -> `packages.id` (`CASCADE ON DELETE`) | Relasi ke paket induk |
| `feature_name` | `VARCHAR(255)` | Not Null | Nama fasilitas |
| `sort_order` | `INT UNSIGNED` | Default `0` | Urutan tampilan fasilitas |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp |

Index gabungan: `(package_id, sort_order)`.

### 2.4 `bookings`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID booking |
| `booking_code` | `VARCHAR(32)` | Unique, Not Null | Kode booking unik berprefiks `WSN` |
| `idempotency_key` | `VARCHAR(64)` | Nullable | Pencegahan duplikasi submit per user |
| `idempotency_hash` | `VARCHAR(64)` | Nullable | Hash SHA-256 payload untuk validasi replay vs konflik |
| `user_id` | `BIGINT UNSIGNED` | FK -> `users.id` (`RESTRICT ON DELETE`) | Pembuat booking (customer) |
| `package_id` | `BIGINT UNSIGNED` | FK -> `packages.id` (`RESTRICT ON DELETE`) | Referensi paket saat booking dibuat |
| `bride_name` | `VARCHAR(255)` | Not Null | Nama calon pengantin wanita |
| `groom_name` | `VARCHAR(255)` | Not Null | Nama calon pengantin pria |
| `phone` | `VARCHAR(20)` | Index, Not Null | Nomor WhatsApp acara ternormalisasi (`628...`) |
| `event_type` | `VARCHAR(100)` | Not Null | Jenis acara |
| `event_date` | `DATE` | Index, Not Null | Tanggal acara (`Asia/Jakarta`) |
| `event_time` | `TIME` | Not Null | Jam acara |
| `venue` | `VARCHAR(255)` | Not Null | Nama lokasi/venue |
| `venue_address` | `TEXT` | Not Null | Alamat lengkap lokasi |
| `notes` | `TEXT` | Nullable | Catatan tambahan dari customer |
| `internal_note` | `TEXT` | Nullable | Catatan internal admin (tidak boleh bocor ke endpoint customer) |
| `package_name_snapshot` | `VARCHAR(255)` | Not Null | Salinan nama paket saat booking dibuat |
| `package_price_snapshot` | `BIGINT UNSIGNED` | Not Null | Salinan harga paket saat booking dibuat (integer Rupiah) |
| `package_features_snapshot` | `JSON` | Not Null | Salinan daftar fasilitas paket saat booking dibuat |
| `status` | `VARCHAR(32)` | Index, Default `pending` | `pending`, `contacted`, `negotiation`, `waiting_confirmation`, `confirmed`, `completed`, `cancelled` |
| `confirmed_event_date` | `DATE` | Unique, Nullable | Terisi `event_date` hanya saat `status = confirmed` untuk mencegah double booking di level DB |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp |

Index & constraint tambahan:
- Unique gabungan `(user_id, idempotency_key)` untuk idempotency per customer.
- Index gabungan `(event_date, status)` untuk validasi konflik tanggal `confirmed` dengan row lock.
- Index gabungan `(user_id, created_at)` untuk riwayat booking customer.

### 2.5 `booking_status_logs`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID log |
| `booking_id` | `BIGINT UNSIGNED` | FK -> `bookings.id` (`RESTRICT ON DELETE`) | Booking terkait |
| `changed_by` | `BIGINT UNSIGNED` | Nullable, FK -> `users.id` (`NULL ON DELETE`) | Aktor yang mengubah status |
| `old_status` | `VARCHAR(32)` | Nullable | Status sebelumnya (`null` pada log awal `pending`) |
| `new_status` | `VARCHAR(32)` | Not Null | Status baru |
| `note` | `TEXT` | Nullable | Catatan/alasan perubahan status |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp perubahan |

Index gabungan: `(booking_id, created_at)`.

### 2.6 `galleries`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID item galeri |
| `title` | `VARCHAR(255)` | Not Null | Judul foto/galeri |
| `description` | `TEXT` | Nullable | Deskripsi singkat |
| `category` | `VARCHAR(100)` | Nullable, Index | Kategori (Akad, Resepsi, Selebrasi) |
| `image` | `VARCHAR(255)` | Not Null | Path/URL gambar (seeder awal memakai placeholder berlabel jelas) |
| `is_active` | `BOOLEAN` | Index, Default `true` | Status tampil di endpoint publik |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp |

### 2.7 `app_settings`
| Kolom | Tipe | Aturan / Constraint | Keterangan |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | PK, Auto Increment | ID setting |
| `setting_key` | `VARCHAR(100)` | Unique, Not Null | Kunci konfigurasi publik |
| `setting_value` | `TEXT` | Nullable | Nilai konfigurasi publik |
| `created_at`, `updated_at` | `TIMESTAMP` | Nullable | Timestamp |

> Tabel sistem Laravel bawaan (`password_reset_tokens`, `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`) juga dibuat oleh migrasi standar Laravel.

---

## 3. Aturan Integritas, Snapshot, dan Keamanan Data

1. **Perlindungan Histori (`RESTRICT ON DELETE`):**
   - `bookings.user_id`, `bookings.package_id`, dan `booking_status_logs.booking_id` menggunakan `RESTRICT ON DELETE` sehingga penghapusan user atau paket tidak pernah menghapus histori transaksi booking maupun log status.
   - Pengarsipan paket menggunakan `SoftDeletes` (`packages.deleted_at`) dan `Booking::package()` memakai `withTrashed()`.
2. **Representasi Uang (Tanpa `float`):**
   - Seluruh kolom nominal (`packages.price` dan `bookings.package_price_snapshot`) memakai `BIGINT UNSIGNED` dalam satuan Rupiah bulat (mis. `1500000` untuk `Rp1.500.000`).
3. **Snapshot Paket (`Booking::buildPackageSnapshot()`):**
   - Saat booking dibuat, nama, harga, dan daftar fasilitas paket disalin ke `bookings`. Perubahan harga/fasilitas/soft-delete pada `packages` di kemudian hari tidak memengaruhi booking yang sudah tercatat.
4. **Normalisasi Nomor WhatsApp (`App\Support\PhoneNormalizer`):**
   - Semua input nomor WhatsApp dinormalisasi menjadi digit `628...` sebelum validasi unik & penyimpanan agar format `08...`, `+62 8...`, atau `628...` tidak menyebabkan duplikasi akun.
5. **Zona Waktu (`Asia/Jakarta`):**
   - Konfigurasi aplikasi Laravel menggunakan `Asia/Jakarta`; tanggal acara disimpan sebagai `DATE` dan jam acara sebagai `TIME`.

---

## 4. Seeder Awal dan Pembuatan Admin Aman

- **`PackageSeeder`:** Mengisi **Paket Aruna** (`Rp1.500.000`, 4 crew, 10 fasilitas), **Paket Maheswara** (`Rp2.000.000`, 5 crew, 10 fasilitas), dan **Paket Paramita** (`Rp2.500.000`, 6 crew, 12 fasilitas) secara idempoten.
- **`AppSettingSeeder`:** Mengisi nama usaha, tagline, nomor WhatsApp (`0858 6975 7356` / `6285869757356`), dan zona waktu operasional; field `instagram` dan `tiktok` dibiarkan kosong hingga dikonfirmasi pemilik proyek.
- **`GallerySeeder`:** Mengisi 3 item `[Placeholder]` yang ditandai jelas (`placeholder://wasana/...`) sampai aset foto resmi WASANA tersedia.
- **`AdminSeeder` & `wasana:create-admin`:** Tidak menyimpan password admin default di source code maupun `.env.example`. `AdminSeeder` hanya membuat akun admin bila `ADMIN_SEED_PHONE` dan `ADMIN_SEED_PASSWORD` diisi di environment; untuk pembuatan interaktif aman, jalankan:
  ```bash
  php artisan wasana:create-admin
  ```
