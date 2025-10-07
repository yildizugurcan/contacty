# Contacty

Flutter tabanlı bir kişi yönetimi uygulaması. REST API ile senkronizasyon, yerel veri depolama ve telefon rehberi entegrasyonu sağlar.

## Özellikler

- Kişi CRUD işlemleri (oluşturma, okuma, güncelleme, silme)
- Gerçek zamanlı arama ve filtreleme
- Kamera/galeri ile fotoğraf ekleme
- Telefon rehberine kaydetme
- Offline çalışabilme
- Pull-to-refresh ile veri yenileme
- Swipe gesture ile hızlı düzenleme/silme

## Mimari

Clean Architecture prensiplerine göre üç katmanlı yapı:

- **Presentation**: UI, state management (Riverpod)
- **Domain**: Use case'ler ve business logic
- **Data**: API entegrasyonu, Hive ile local storage

## Kullanılan Paketler

**State Management**
- `flutter_riverpod` (2.4.10)
- `riverpod` (2.5.0)

**Veri & Network**
- `hive` (2.2.3) - Yerel veritabanı
- `dio` (5.4.0) - HTTP client
- `pretty_dio_logger` (1.3.1)

**Platform**
- `flutter_contacts` (1.1.7+1) - Rehber erişimi
- `image_picker` (1.0.7) - Kamera/galeri
- `path_provider` (2.1.2)

**UI**
- `flutter_screenutil` (5.9.0) - Responsive design
- `flutter_svg` (2.0.17)
- `lottie` (3.1.0)
- `flutter_slidable` (3.0.1)
- `palette_generator` (0.3.3+3)

**Utils**
- `uuid` (4.3.3)

## Kurulum

```bash
# Bağımlılıkları yükle
flutter pub get

# Code generation
flutter pub run build_runner build --delete-conflicting-outputs

# Uygulamayı çalıştır
flutter run
```

## Gereksinimler

- Flutter SDK ≥ 3.9.2
- Android SDK 21+
- iOS 12+

## Build

```bash
# Debug
flutter run --debug

# Release APK
flutter build apk --release

# App Bundle
flutter build appbundle --release
```

## Proje Yapısı

```
lib/
├── contacts/
│   ├── data/
│   │   ├── datasource/    # API & local data source
│   │   ├── model/         # Data models
│   │   └── repository/    # Repository implementation
│   ├── domain/
│   │   ├── entity/        # Business entities
│   │   ├── repository/    # Repository interfaces
│   │   └── usecase/       # Business logic
│   └── presentation/
│       ├── notifier/      # State notifiers
│       ├── provider/      # Riverpod providers
│       ├── state/         # State models
│       ├── view/          # Pages
│       └── widget/        # Custom widgets
└── core/
    ├── hive/             # Hive managers
    ├── network/          # API client
    ├── theme/            # Themes & styles
    ├── utils/            # Helper functions
    └── widgets/          # Common widgets
```

## API Yapılandırması

API endpoint'leri `lib/core/network/api_constants.dart` dosyasında tanımlıdır.

## İletişim

Sorularınız için proje sahibi ile iletişime geçebilirsiniz.
