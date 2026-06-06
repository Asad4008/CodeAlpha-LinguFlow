# Environment Setup — LinguaFlow

## Flutter App (dart-define variables)

Pass these when running or building:

```bash
flutter run \
  --dart-define=BACKEND_URL=https://your-api.railway.app
```

| Variable | Description | Default |
|----------|-------------|---------|
| `BACKEND_URL` | Backend API base URL | `http://localhost:3000` |

---

## Backend (.env)

Copy `.env.example` to `.env` and fill in values:

| Variable | Required | Description |
|----------|----------|-------------|
| `PORT` | No | Server port (default: 3000) |
| `NODE_ENV` | No | `development` or `production` |
| `MICROSOFT_TRANSLATOR_KEY` | **Yes** | Azure Translator API key |
| `MICROSOFT_TRANSLATOR_REGION` | **Yes** | Azure region (e.g., `eastus`) |
| `GOOGLE_TRANSLATE_API_KEY` | No | Google Translate fallback key |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | **Yes** | Firebase Admin SDK service account JSON string |
| `ALLOWED_ORIGINS` | No | CORS allowed origins (comma-separated) |
| `RATE_LIMIT_MAX` | No | Max requests per 15 min (default: 100) |
| `TRANSLATE_RATE_LIMIT_MAX` | No | Max translate requests per min (default: 30) |

---

## How to Get API Keys

### Microsoft Azure Translator

1. Go to [Azure Portal](https://portal.azure.com)
2. Create a resource: **Cognitive Services → Translator**
3. Choose tier: **Free F0** (2M chars/month free) or **S1**
4. Copy **Key 1** and **Location** from Keys and Endpoint

### Google Cloud Translation API

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Enable **Cloud Translation API**
3. Create credentials → **API Key**
4. Restrict key to Cloud Translation API only

### Firebase Service Account

1. Firebase Console → Project Settings → Service Accounts
2. Generate new private key → Download JSON
3. Set `FIREBASE_SERVICE_ACCOUNT_JSON` to the entire JSON string

---

## Development Setup

```bash
# Clone the project
git clone https://github.com/your-org/linguaflow.git

# Flutter setup
cd linguaflow
flutter pub get
flutterfire configure  # configure Firebase

# Backend setup
cd backend
cp .env.example .env
# Edit .env with your keys
# npm install (requires Node.js)
# npm run dev
```
