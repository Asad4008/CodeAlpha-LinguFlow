# Deployment Guide — LinguaFlow

## Backend Deployment

---

### Option 1: Railway (Recommended)

1. Create account at [railway.app](https://railway.app)
2. Click **"New Project"** → **"Deploy from GitHub repo"**
3. Select your repository
4. Set root directory to `backend/`
5. Add environment variables in Railway dashboard:

```env
MICROSOFT_TRANSLATOR_KEY=your_key
MICROSOFT_TRANSLATOR_REGION=eastus
GOOGLE_TRANSLATE_API_KEY=your_key
FIREBASE_SERVICE_ACCOUNT_JSON={"type":"service_account",...}
NODE_ENV=production
ALLOWED_ORIGINS=https://your-app.web.app
```

6. Railway auto-detects Node.js and deploys
7. Copy the generated URL (e.g., `https://linguaflow-api.railway.app`)

---

### Option 2: Render

1. Create account at [render.com](https://render.com)
2. Click **"New Web Service"** → Connect GitHub
3. **Root Directory:** `backend`
4. **Build Command:** `npm install`
5. **Start Command:** `node server.js`
6. Add environment variables
7. Deploy

---

### Option 3: Docker (VPS/Ubuntu)

```bash
# Clone repository
git clone https://github.com/your-org/linguaflow.git
cd linguaflow/backend

# Copy and configure env
cp .env.example .env
nano .env  # Add your API keys

# Build and run
docker-compose up -d

# Check status
docker-compose ps
docker-compose logs -f api
```

**Nginx reverse proxy** (optional):

```nginx
server {
    listen 80;
    server_name api.yourdomain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

---

## Flutter Deployment

### Android APK

```bash
# Debug APK
flutter build apk --debug --dart-define=BACKEND_URL=https://your-api.railway.app

# Release APK (signed)
flutter build apk --release --dart-define=BACKEND_URL=https://your-api.railway.app

# App Bundle (for Play Store)
flutter build appbundle --release --dart-define=BACKEND_URL=https://your-api.railway.app
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

### iOS

```bash
# Requires macOS + Xcode
flutter build ios --release --dart-define=BACKEND_URL=https://your-api.railway.app
```

---

### Web (Firebase Hosting)

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Build web app
flutter build web --release --dart-define=BACKEND_URL=https://your-api.railway.app

# Initialize Firebase Hosting (first time only)
firebase init hosting
# Public directory: build/web
# Single-page app: Yes

# Deploy
firebase deploy --only hosting
```

Your app will be live at: `https://YOUR_PROJECT_ID.web.app`
