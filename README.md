# LinguaFlow 🌐

**AI-powered multilingual translation application** built with Flutter, Firebase, and Node.js.

[![Flutter](https://img.shields.io/badge/Flutter-3.44.1-blue?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-orange?logo=firebase)](https://firebase.google.com)
[![Node.js](https://img.shields.io/badge/Node.js-20+-green?logo=node.js)](https://nodejs.org)

---

## ✨ Features

- 🔤 **Instant Translation** — Microsoft Translator + Google Translate fallback
- 🗣️ **Text-to-Speech** — Listen to translations in any language
- 📋 **Copy & Share** — One-tap copy or share to any app
- ❤️ **Favorites** — Save your most-used translations
- 📜 **History** — Full translation history synced to Firebase
- 🔐 **Authentication** — Email/password + Google Sign-In
- 🌐 **14+ Languages** — Dynamically fetched from backend
- 📱 **Cross-platform** — Android, iOS, Web

---

## 📁 Project Structure

```
linguaflow/
├── lib/                       # Flutter app
│   ├── core/                  # Shared infrastructure
│   │   ├── config/            # Theme, router, app config
│   │   ├── constants/         # App and API constants
│   │   ├── errors/            # Failure types, exceptions
│   │   ├── network/           # Dio client + interceptors
│   │   ├── services/          # Firebase, analytics, storage
│   │   └── shared/widgets/    # Reusable UI components
│   ├── features/
│   │   ├── auth/              # Login, register, forgot password
│   │   ├── translation/       # Home screen, translation logic
│   │   ├── history/           # Translation history
│   │   ├── favorites/         # Saved translations
│   │   └── profile/           # User profile
│   ├── firebase_options.dart  # Firebase config (generated)
│   └── main.dart              # Entry point
├── backend/                   # Node.js API
│   ├── src/
│   │   ├── config/            # Firebase, environment
│   │   ├── controllers/       # Request handlers
│   │   ├── services/          # Translation APIs
│   │   ├── middleware/        # Auth, rate limit, validation
│   │   ├── routes/            # Express routers
│   │   └── utils/             # Logger, response helpers
│   ├── server.js
│   ├── Dockerfile
│   └── docker-compose.yml
├── firestore.rules            # Firestore security rules
└── docs/                      # Documentation
```

---

## 🚀 Quick Start

### Prerequisites

- Flutter 3.44.1+
- Node.js 18+
- Firebase project (see [FIREBASE_SETUP.md](FIREBASE_SETUP.md))
- Microsoft Azure Translator API key
- Google Cloud Translation API key (optional fallback)

### 1. Flutter App

```bash
# Install dependencies
flutter pub get

# Configure Firebase (see FIREBASE_SETUP.md)
flutterfire configure

# Run on web
flutter run -d chrome --dart-define=BACKEND_URL=http://localhost:3000

# Run on Android
flutter run -d android --dart-define=BACKEND_URL=http://10.0.2.2:3000
```

### 2. Backend API

```bash
cd backend

# Copy environment config
cp .env.example .env
# Edit .env with your API keys

# Install dependencies (requires Node.js)
npm install

# Start development server
npm run dev

# Or with Docker
docker-compose up -d
```

---

## 🔧 Environment Configuration

### Flutter (dart-define)

```bash
flutter run \
  --dart-define=BACKEND_URL=https://your-api.railway.app
```

### Backend (.env)

```env
MICROSOFT_TRANSLATOR_KEY=your_key
MICROSOFT_TRANSLATOR_REGION=eastus
GOOGLE_TRANSLATE_API_KEY=your_key
FIREBASE_SERVICE_ACCOUNT_JSON={"type":"service_account",...}
```

---

## 🏗️ Architecture

**Clean Architecture** with feature-based folder structure:

```
Feature
├── data/
│   ├── datasources/    # Remote API calls (Firebase, Dio)
│   ├── models/         # JSON/Firestore serialization
│   └── repositories/   # Repository implementations
├── domain/
│   ├── entities/       # Pure data classes
│   ├── repositories/   # Abstract interfaces
│   └── usecases/       # Business logic
└── presentation/
    ├── providers/      # Riverpod state management
    └── screens/        # Flutter UI screens
```

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [API_DOCUMENTATION.md](API_DOCUMENTATION.md) | REST API reference |
| [FIREBASE_SETUP.md](FIREBASE_SETUP.md) | Firebase configuration guide |
| [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) | Deploy to Railway/Render/VPS |
| [ENVIRONMENT_SETUP.md](ENVIRONMENT_SETUP.md) | Environment variables reference |

---

## 📄 License

MIT License — © 2026 LinguaFlow
