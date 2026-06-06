# Firebase Setup Guide — LinguaFlow

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click **"Add project"** → Name it `linguaflow-app`
3. Enable Google Analytics (recommended)
4. Click **"Create project"**

---

## Step 2: Enable Authentication

1. In Firebase Console → **Authentication** → **Get Started**
2. Enable **Email/Password** provider
3. Enable **Google** provider
   - Add your OAuth client ID from [Google Cloud Console](https://console.cloud.google.com)
   - Add your app's SHA-1 fingerprint for Android

---

## Step 3: Create Firestore Database

1. Firebase Console → **Firestore Database** → **Create database**
2. Start in **production mode**
3. Choose your region (e.g., `us-central1`)

### Deploy Security Rules

```bash
firebase deploy --only firestore:rules
```

Or copy the contents of `firestore.rules` into the Firebase Console → Firestore → Rules tab.

---

## Step 4: Enable Firebase Services

Enable these services in the Firebase Console:

- **Firebase Analytics** — Enabled by default
- **Firebase Crashlytics** — Analytics → Crashlytics → Get Started
- **Firebase Cloud Messaging** — Cloud Messaging → Get Started

---

## Step 5: Register Your Apps

### Android
1. Firebase Console → **Project Overview** → Android icon
2. Package name: `com.linguaflow.app`
3. Download `google-services.json`
4. Place in: `linguaflow/android/app/google-services.json`

### iOS
1. Firebase Console → iOS icon
2. Bundle ID: `com.linguaflow.app`
3. Download `GoogleService-Info.plist`
4. Place in: `linguaflow/ios/Runner/GoogleService-Info.plist`

### Web
1. Firebase Console → Web icon
2. Register app name: `LinguaFlow Web`
3. Copy the Firebase config object

---

## Step 6: Install FlutterFire CLI

```bash
# Install globally
dart pub global activate flutterfire_cli

# Configure (run from Flutter project root)
cd linguaflow
flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
```

This generates `lib/firebase_options.dart` automatically.

---

## Step 7: Firebase Admin SDK (Backend)

1. Firebase Console → **Project Settings** → **Service Accounts**
2. Click **"Generate new private key"**
3. Download the JSON file
4. Set environment variable:

```env
FIREBASE_SERVICE_ACCOUNT_JSON={"type":"service_account","project_id":"..."}
```

Or use the file path:

```bash
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
```

---

## Firestore Collections Structure

```
users/{uid}
  ├── email: string
  ├── displayName: string
  ├── photoUrl: string | null
  ├── totalTranslations: number
  ├── totalFavorites: number
  ├── createdAt: timestamp
  └── updatedAt: timestamp

translation_history/{uid}/items/{id}
  ├── sourceText: string
  ├── translatedText: string
  ├── sourceLanguage: string (code, e.g. "en")
  ├── targetLanguage: string (code, e.g. "ur")
  ├── sourceLanguageName: string
  ├── targetLanguageName: string
  ├── isFavorite: boolean
  └── createdAt: timestamp

favorites/{uid}/items/{id}
  └── (same structure as history items)
```
