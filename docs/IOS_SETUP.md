# Menjalankan Posyandu Digital di iOS (butuh Mac)

Kode aplikasi sudah disiapkan untuk iOS (`flutter create --platforms ios,android`), dan nama tampilan iOS (`CFBundleDisplayName`) sudah "Posyandu Digital". Versi iOS **belum pernah dibangun atau diuji**, karena kelompok kami hanya memakai laptop Windows. Langkah di bawah ini untuk siapa pun yang punya Mac.

## 1. Kebutuhan
| Alat | Versi | Cek |
|---|---|---|
| macOS | 14 (Sonoma) atau lebih baru | `sw_vers` |
| Xcode | 16 atau lebih baru, sudah dibuka sekali dan lisensinya diterima | `xcodebuild -version` |
| Flutter | stable 3.47 atau lebih baru | `flutter --version` |
| CocoaPods | 1.15+ (Flutter baru bisa memakai Swift Package Manager, tetapi beberapa plugin masih butuh CocoaPods) | `pod --version` |

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
flutter doctor        # bagian Xcode harus centang hijau
```

## 2. Ambil kode dan pasang paket
```bash
git clone <URL-repo-GitHub>
cd posyandu-digital/app
flutter pub get
cd ios && pod install && cd ..     # jika diminta
```

## 3. Jalankan di iOS Simulator
```bash
open -a Simulator                   # atau: xcrun simctl boot "iPhone 16"
flutter devices                     # pastikan iPhone simulator muncul
flutter run -d "iPhone 16"
```

## 4. Jalankan unit test (sama seperti di Windows)
```bash
flutter test
```

## 5. (Opsional) E2E Maestro di iOS
Flow di `.maestro/` memakai `Semantics(identifier:, container: true)`, yang di iOS menjadi `accessibilityIdentifier`. Jadi flow yang sama bisa dipakai tanpa perubahan:
```bash
brew install maestro    # atau: curl -fsSL "https://get.maestro.mobile.dev" | bash
xcrun simctl list devices booted          # catat UDID
maestro --device <UDID> test .maestro/flows/
```
Catatan: `hideKeyboard` kadang tidak andal di iOS. Jika gagal, ketuk teks label di layar untuk menutup keyboard.

## 6. Menjalankan di iPhone asli
1. Buka `app/ios/Runner.xcworkspace` di Xcode.
2. Pilih target **Runner**, lalu tab **Signing & Capabilities**: pilih Team (Apple ID), dan ubah Bundle Identifier jika bentrok, misalnya `id.posyandu.posyanduDigital.<namakamu>`.
3. Colokkan iPhone, aktifkan Developer Mode di iPhone, lalu `flutter run -d <nama-iphone>`.

## Hal yang perlu dicek khusus iOS
- **Bagikan file cadangan** (`share_plus`): di iPad, menu bagikan butuh posisi asal. Di iPhone seharusnya langsung muncul.
- **Pilih file cadangan** (`file_picker`): memakai aplikasi Files. Pastikan file `.json` hasil cadangan tersimpan di Files/iCloud Drive dulu.
- **Lokasi database**: SQLite (`sqflite`) tersimpan di folder aplikasi. Seperti di Android, data hilang jika aplikasi dihapus.
