# GreenCure - Herbal Health Consultation App

GreenCure adalah aplikasi mobile Flutter yang menyediakan informasi lengkap tentang obat herbal, tutorial pembuatan, resep, dan galeri tanaman herbal dengan fitur konsultasi AI.

## Fitur Utama

### 🔐 Autentikasi
- **Login**: Masuk dengan email dan kata sandi
- **Daftar**: Buat akun baru dengan informasi lengkap
- **Lupa Password**: Reset kata sandi melalui email
- **Profil**: Lihat dan kelola informasi pengguna

### 📚 Tutorial
- Tutorial pembuatan teh herbal
- Panduan membuat tinkture herbal
- Cara menggunakan kompres alami
- Detail langkah-langkah lengkap

### 🍵 Resep Herbal
- Resep ramuan jahe dan kunyit
- Detoks mint dan lemon
- Sirup relaksasi lavender
- Daftar bahan dan langkah-langkah

### 💬 Konsultasi
- Informasi kontak ahli herbal
- Email: contact@greencure.app
- Fitur chat interaktif (coming soon)

### 🌿 Galeri Tanaman
- Lidah buaya (Aloe vera)
- Kunyit (Curcuma longa)
- Daun mint (Mentha spicata)
- Bunga lavender (Lavandula angustifolia)
- Informasi manfaat dan penggunaan

### 🔍 Pencarian
- Cari tutorial, resep, dan tanaman herbal
- Filter berdasarkan kata kunci
- Pencarian real-time

## Teknologi yang Digunakan

- **Flutter**: Framework mobile development
- **Provider**: State management
- **Shared Preferences**: Local storage
- **Cached Network Image**: Image caching
- **Email Validator**: Form validation
- **HTTP**: Network requests

## Struktur Proyek

```
lib/
├── constants/          # Warna dan tema aplikasi
├── models/            # Model data (User, Tutorial, Recipe, Gallery)
├── providers/          # State management (Auth, App)
├── screens/           # Halaman aplikasi
│   ├── auth/          # Login, Signup, Forgot Password
│   ├── main_menu_screen.dart
│   ├── profile_screen.dart
│   ├── tutorial_screen.dart
│   ├── recipe_screen.dart
│   ├── consultation_screen.dart
│   └── gallery_screen.dart
├── widgets/            # Komponen UI yang dapat digunakan kembali
└── main.dart          # Entry point aplikasi
```

## Instalasi dan Menjalankan

1. **Clone repository**
   ```bash
   git clone <repository-url>
   cd greencure
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run aplikasi**
   ```bash
   flutter run
   ```

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.2
  http: ^1.2.2
  cached_network_image: ^3.3.1
  shared_preferences: ^2.2.3
  email_validator: ^2.1.17
```

## Fitur UI/UX

### 🎨 Design System
- **Warna**: Palet hijau yang menenangkan
- **Typography**: Font Inter untuk keterbacaan optimal
- **Spacing**: Konsisten dengan 8px grid
- **Shadows**: Elevation yang halus untuk depth

### 📱 Responsive Design
- Optimized untuk mobile (Android/iOS)
- Layout yang adaptif
- Touch-friendly interface

### ♿ Accessibility
- Screen reader support
- High contrast colors
- Keyboard navigation
- Semantic labels

## State Management

Aplikasi menggunakan **Provider** untuk state management:

- **AuthProvider**: Mengelola autentikasi pengguna
- **AppProvider**: Mengelola data aplikasi (tutorial, resep, galeri)

## Data Storage

- **Shared Preferences**: Menyimpan data pengguna lokal
- **In-Memory**: Data tutorial, resep, dan galeri
- **Network Images**: Cached untuk performa optimal

## Performance Optimizations

- **Lazy Loading**: Komponen dimuat sesuai kebutuhan
- **Image Caching**: Gambar di-cache untuk performa
- **Memoization**: Widget di-optimize dengan React.memo equivalent
- **Efficient Rebuilds**: Minimal rebuild dengan Provider

## Testing

```bash
# Run tests
flutter test

# Run integration tests
flutter drive --target=test_driver/app.dart
```

## Build untuk Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

## Kontribusi

1. Fork repository
2. Buat feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

## Lisensi

Distributed under the MIT License. See `LICENSE` for more information.

## Kontak

- **Email**: contact@greencure.app
- **Project Link**: [https://github.com/username/green-cure](https://github.com/username/green-cure)

---

**GreenCure** - Teman terpercaya Anda untuk obat herbal 🌿