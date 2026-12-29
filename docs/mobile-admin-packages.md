# Manajemen Paket & Upload Foto Admin — WASANA Mobile

Dokumen ini menjelaskan modul pengelolaan paket layanan wedding untuk Admin pada **WASANA Mobile** (`AdminPackagesScreen`, `AdminPackageDetailScreen`, dan `AdminPackageFormScreen`).

---

## 1. Daftar & Detail Paket (`AdminPackagesScreen` & `AdminPackageDetailScreen`)

- Sumber data: `GET /api/v1/admin/packages` dan `GET /api/v1/admin/packages/{id}`.
- **Pencarian, Filter, & Pagination:**
  - Search nama/slug paket dengan debounce 350 ms.
  - Filter `ChoiceChip`: `Semua`, `Aktif`, dan `Nonaktif`.
  - Pagination *Muat Lebih Banyak* (15 paket per halaman).
- **Informasi Kartu & Detail:**
  - Foto paket (atau kotak berlabel *Placeholder* bila gambar berupa placeholder/kosong).
  - Badge status `Aktif` / `Nonaktif`.
  - Harga dalam format Rupiah (`Rp1.500.000`, `Rp2.000.000`, `Rp2.500.000`), jumlah crew, jumlah fasilitas, serta jumlah booking terkait (`bookings_count`).
  - Daftar lengkap fasilitas terurut (`sort_order`) dan catatan bahwa perubahan harga/fasilitas tidak mengubah snapshot booking lama.

---

## 2. Tambah & Edit Paket (`AdminPackageFormScreen`)

- **Create Mode:** `POST /api/v1/admin/packages` (`/admin/packages/create`).
- **Edit Mode:** `PATCH` / `POST(_method=PATCH)` ke `/api/v1/admin/packages/{id}` (`/admin/packages/:id/edit`).
- **Aturan Input:**
  - **Harga:** Field menerima angka bulat (`FilteringTextInputFormatter.digitsOnly`) dan menampilkan pratinjau format Rupiah langsung (`Tampilan harga: Rp1.500.000`). Payload dikirim sebagai `int` Rupiah ke API, bukan string terformat.
  - **Jumlah Crew:** Bilangan bulat positif (`>= 1`).
  - **Dynamic Feature List (`ReorderableListView`):** Admin dapat menambah baris fasilitas, mengedit teks fasilitas, menghapus baris, serta menggeser (drag handle) atau memindahkan urutan naik/turun sebelum disimpan.
  - **Status Aktif (`is_active`):** Switch untuk mengaktifkan atau menonaktifkan paket dari halaman pemesanan publik.

---

## 3. Validasi & Upload Foto Paket (`AdminImagePickerService`)

- Memanfaatkan `image_picker` (`ImageSource.gallery`) dan `PackageImageValidator`:
  - Format diizinkan: **JPEG, PNG, dan WebP**.
  - Ukuran maksimal file: **5 MB (`5 * 1024 * 1024` bytes)**.
- **Preview & Keamanan Upload:**
  - Gambar valid yang dipilih langsung ditampilkan sebagai pratinjau memori (`Image.memory`) beserta nama dan ukuran file sebelum diunggah.
  - Jika pemilihan file tidak valid (MIME/ekstensi ditolak atau ukuran `> 5 MB`), pesan error ditampilkan tanpa menghapus gambar sebelumnya.
  - **Laravel Multipart Override:** Saat memperbarui paket *dengan* file foto baru, `AdminPackageRemoteDataSource` mengirim `POST /api/v1/admin/packages/{id}` `multipart/form-data` dengan field `_method=PATCH` (karena PHP tidak mengisi `$_FILES` pada HTTP `PATCH` multipart standar). Pembaruan tanpa file baru menggunakan `PATCH` JSON biasa.
  - Apabila upload/simpan gagal di server (`422`/`500`), foto pilihan/lama tetap dipertahankan dan aplikasi tidak mengklaim penyimpanan berhasil.

---

## 4. Nonaktifkan / Arsipkan Paket (`DELETE /api/v1/admin/packages/{id}`)

- Aksi penonaktifan menampilkan `ConfirmationDialog` yang menjelaskan secara eksplisit bahwa paket akan **dinonaktifkan/diarsipkan** agar tidak tampil ke customer baru, sementara **snapshot harga dan fasilitas pada booking lama tetap aman** (bukan `forceDelete`).
- Setelah berhasil, daftar paket, detail paket, dan dashboard statistik admin disegarkan otomatis.
