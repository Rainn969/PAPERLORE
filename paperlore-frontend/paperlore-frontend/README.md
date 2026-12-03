# PAPERLORE Flutter Frontend

## Requirements
- Flutter SDK (stable)
- Android Studio or Chrome
- Backend PAPERLORE running at `http://localhost:3000`

## Install
```bash
flutter pub get
flutter run -d chrome
```

For Android emulator:
```bash
flutter run --dart-define=API_URL=http://10.0.2.2:3000/api
```

For Flutter Web on a different computer, replace `localhost` with the backend computer's LAN IP:
```bash
flutter run -d chrome --web-port 5000 --dart-define=API_URL=http://192.168.1.10:3000/api
```

## Included
- Register and login, JWT stored using Flutter Secure Storage
- Store catalogue, category filters, search, book details
- In-memory cart and checkout to backend
- Order history and cancellation of pending orders
- Profile and logout
- Admin dashboard for adding, editing, and deleting books

Cart data is currently held in app memory; it resets when the app is fully closed. Orders are saved in MySQL after checkout.
