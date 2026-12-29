# Mobile Design System — WASANA Mobile

Dokumen ini menjadi panduan resmi warna, tipografi, spacing, radii, theme, aset, dan komponen UI reusable **WASANA Wedding Organizer**.

---

## 1. Brand Identity & Karakter Visual

- **Nama Brand:** WASANA (`WASANA Wedding Organizer`)
- **Tagline:** *"Wujudkan Momen, Ciptakan Kenangan, Percayakan pada Kami."*
- **Karakter Desain:** Luxury, elegant, minimalist, warm, modern, profesional.
- **Pedoman Gaya:** Hindari dominasi warna pink, ornamen berlebihan, glow, dan gradient mencolok. Manfaatkan whitespace, garis border tipis, dan aksen champagne gold secara proporsional.

---

## 2. Design Tokens (`lib/core/theme/`)

### 2.1 Palet Warna (`WasanaColors`)

| Token | Hex | Kegunaan |
|---|---|---|
| `primaryBlack` | `#100E0B` | Aksi utama Customer, latar Splash Screen, latar Admin |
| `darkBrown` | `#30251C` | Warna sekunder hangat, teks aksen, latar placeholder media |
| `champagneGold` | `#B69A70` | Aksen utama luxury, indikator navigasi aktif, border fokus |
| `ivoryBackground` | `#F4EFE5` | Latar belakang utama layar Customer & publik |
| `warmSurface` | `#FAF8F3` | Permukaan hangat halus |
| `whiteSurface` | `#FFFFFF` | Permukaan kartu Customer & modal terang |
| `textPrimary` | `#171411` | Teks utama tema terang |
| `textSecondary` | `#766F66` | Teks sekunder/keterangan tema terang |
| `borderSubtle` | `#E5DDD0` | Border halus kartu & divider tema terang |
| `adminBackground` | `#100E0B` | Latar utama Admin Console |
| `adminSurface` | `#1B1612` | Permukaan kartu & bottom navigation Admin |
| `adminSurfaceElevated` | `#261E17` | Input field & kontainer ikon Admin |
| `adminBorder` | `#3D3126` | Border halus pada Admin Console |
| `adminTextPrimary` | `#F4EFE5` | Teks utama kontras tinggi di Admin Console |
| `adminTextSecondary` | `#C7BEB2` | Teks sekunder di Admin Console |

Warna semantik (`success`, `warning`, `error`, `info`) digunakan terukur untuk `StatusBadge`, validasi form, dan `ErrorState`.

### 2.2 Tipografi (`WasanaTypography`)

- **Heading (`displaySmall` – `titleLarge`):** Font serif editorial (`serif` / fallback `Georgia`, `Noto Serif`, `Times New Roman`).
- **Body & Label (`titleMedium` – `labelSmall`):** Sans-serif bersih bawaan sistem.
- **Angka & Harga (`WasanaTypography.priceStyle`):** Menggunakan `FontFeature.tabularFigures()` agar nominal Rupiah dan statistik sejajar rapi.

### 2.3 Spacing & Radii

- **Spacing (`WasanaSpacing`):** `xxs=4`, `xs=8`, `sm=12`, `md=16`, `lg=20`, `xl=24`, `xxl=32`, `xxxl=48`, batas lebar konten `maxContentWidth=720`, lebar kompak `maxCompactWidth=480`.
- **Radii (`WasanaRadii`):** `cardRadius=16`, `buttonRadius=12`, `inputRadius=12`, `badgeRadius=999` (pill).

---

## 3. Dual Theme System

1. **`CustomerTheme.theme` (`WasanaTheme.customerTheme`):** Latar `#F4EFE5` (Ivory), kartu putih `#FFFFFF`, teks `#171411` / `#30251C`, aksen fokus & navigasi aktif champagne gold `#B69A70`.
2. **`AdminTheme.theme` (`WasanaTheme.adminTheme`):** Latar `#100E0B`, kartu `#1B1612`, border `#3D3126`, teks ivory `#F4EFE5`, tombol utama dan tab aktif `#B69A70` (Champagne Gold).

---

## 4. Katalog Komponen Reusable (`lib/core/widgets/`)

1. `WasanaWordmark` — Wordmark serif placeholder atau asset logo dari `AssetConfig`.
2. `PrimaryButton` — Tombol CTA utama dengan indikator `isLoading` & anti double-tap.
3. `SecondaryButton` — Tombol sekunder menggunakan warna sekunder tema.
4. `OutlineButton` — Tombol outline champagne gold.
5. `AppCard` — Kartu seragam yang adaptif terhadap theme Customer & Admin.
6. `AppTextField` — Input teks form terstandar dengan label di atas field.
7. `PasswordField` — Input password dengan tombol toggle visibilitas & tooltip aksesibilitas.
8. `LoadingWidget` — Indikator pemuatan beraksen champagne gold.
9. `EmptyState` — Tampilan kondisi kosong dengan opsional aksi.
10. `ErrorState` — Tampilan kesalahan jaringan/server aman dengan tombol `Coba Lagi`.
11. `StatusBadge` — Lencana visual untuk seluruh 7 status `BookingStatus` pada mode terang dan gelap.
12. `SectionHeader` — Judul section serif dengan subtitle dan tautan opsional.
13. `PackageCard` — Kartu paket menampilkan foto/placeholder, jumlah crew, harga `CurrencyFormatter`, dan pratinjau fasilitas.
14. `ProfileAvatar` — Avatar inisial dengan cincin champagne gold dan fallback foto jaringan.
15. `AppDivider` — Garis pemisah tipis dengan label opsional.
16. `ConfirmationDialog` (`showWasanaConfirmationDialog`) — Dialog konfirmasi standar untuk aksi penting/destruktif.

---

## 5. Manajemen Asset & Penggantian Placeholder Logo

- Seluruh asset disimpan di `mobile/assets/images/`, `mobile/assets/icons/`, dan `mobile/assets/fonts/`.
- Selama logo resmi WASANA belum diserahkan oleh pemilik proyek, aplikasi menampilkan wordmark teks serif `WASANA` melalui `WasanaWordmark`.
- Untuk mengganti logo ketika file PNG/SVG resmi tersedia:
  1. Simpan file logo ke `mobile/assets/images/`.
  2. Daftarkan path asset di `mobile/pubspec.yaml` di bagian `flutter.assets`.
  3. Isi `logoLightOnDarkAssetPath` dan `logoDarkOnLightAssetPath` di [asset_config.dart](../mobile/lib/core/config/asset_config.dart).
- **Dilarang** memasukkan foto dokumentasi pernikahan hasil pencarian internet sebagai portofolio resmi WASANA.
