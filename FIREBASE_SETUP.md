# Hướng dẫn cấu hình Firebase

Dự án này sử dụng Firebase cho xác thực, cơ sở dữ liệu và lưu trữ. Các file cấu hình Firebase đã được loại trừ khỏi Git vì lý do bảo mật.

## Các file cần thiết (không có trong repository)

1. `android/app/google-services.json`
2. `ios/Runner/GoogleService-Info.plist`  
3. `lib/firebase_options.dart`

## Cách thiết lập Firebase

### Bước 1: Tạo dự án Firebase

1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Tạo một dự án mới hoặc chọn dự án hiện có
3. Bật các dịch vụ sau:
   - Authentication (Email/Password)
   - Cloud Firestore
   - Firebase Storage

### Bước 2: Thêm ứng dụng Android

1. Trong Firebase Console, chọn "Add app" > Android
2. Package name: `com.example.danhom2_udbmhx` (hoặc xem trong `android/app/build.gradle.kts`)
3. Tải xuống file `google-services.json`
4. Đặt file vào: `android/app/google-services.json`

### Bước 3: Thêm ứng dụng iOS (nếu cần)

1. Trong Firebase Console, chọn "Add app" > iOS
2. Bundle ID: xem trong `ios/Runner/Info.plist`
3. Tải xuống file `GoogleService-Info.plist`
4. Đặt file vào: `ios/Runner/GoogleService-Info.plist`

### Bước 4: Cài đặt FlutterFire CLI và tạo firebase_options.dart

```bash
# Cài đặt FlutterFire CLI
dart pub global activate flutterfire_cli

# Đăng nhập Firebase
firebase login

# Cấu hình Firebase cho dự án Flutter
flutterfire configure
```

Lệnh trên sẽ tự động tạo file `lib/firebase_options.dart`

### Bước 5: Cấu hình Firestore Rules

Sao chép nội dung từ `firestore.rules` và cập nhật trong Firebase Console > Firestore Database > Rules

## Lưu ý bảo mật

⚠️ **KHÔNG BAO GIỜ** commit các file cấu hình Firebase vào Git repository công khai!

Các file này chứa thông tin nhạy cảm về dự án Firebase của bạn.

