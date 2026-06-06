# API Documentation — LinguaFlow Backend

**Base URL:** `https://your-api.railway.app` (or `http://localhost:3000` locally)

All endpoints return JSON. Authenticated endpoints require a Firebase ID token.

---

## Authentication

All protected endpoints require:

```
Authorization: Bearer <firebase_id_token>
```

---

## Health Check

### `GET /api/health`

Public endpoint to verify the API is running.

**Response:**
```json
{
  "status": "ok",
  "timestamp": "2026-06-06T12:00:00.000Z"
}
```

---

## Languages

### `GET /api/languages`

Returns the list of supported translation languages. Public endpoint.

**Response:**
```json
{
  "success": true,
  "languages": [
    { "code": "en", "name": "English", "flag": "🇺🇸", "nativeName": "English" },
    { "code": "ur", "name": "Urdu", "flag": "🇵🇰", "nativeName": "اردو" }
  ]
}
```

---

## Translation

### `POST /api/translate`

Translate text using Microsoft Translator (with Google Translate fallback).

**Auth:** Required  
**Rate Limit:** 30 requests/minute

**Request Body:**
```json
{
  "text": "Hello, how are you?",
  "source": "en",
  "target": "ur"
}
```

**Response:**
```json
{
  "success": true,
  "translatedText": "ہیلو، آپ کیسے ہیں؟",
  "provider": "microsoft"
}
```

**Error Responses:**
```json
{ "success": false, "message": "Translation service unavailable." }
{ "success": false, "message": "Validation failed", "errors": [...] }
```

---

## History

### `GET /api/history`

Get user's translation history (most recent 100 items).

**Auth:** Required

**Response:**
```json
{
  "success": true,
  "items": [
    {
      "id": "uuid",
      "sourceText": "Hello",
      "translatedText": "ہیلو",
      "sourceLanguage": "en",
      "targetLanguage": "ur",
      "createdAt": "2026-06-06T12:00:00.000Z"
    }
  ],
  "count": 1
}
```

---

### `DELETE /api/history/:id`

Delete a single history item.

**Auth:** Required

**Response:**
```json
{ "success": true, "message": "History item deleted" }
```

---

### `DELETE /api/history`

Clear all translation history for the user.

**Auth:** Required

**Response:**
```json
{ "success": true, "message": "Cleared 42 history items" }
```

---

## Favorites

### `GET /api/favorites`

Get user's favorite translations.

**Auth:** Required

**Response:**
```json
{
  "success": true,
  "items": [...],
  "count": 5
}
```

---

### `POST /api/favorites`

Save a translation as a favorite.

**Auth:** Required

**Request Body:**
```json
{
  "sourceText": "Hello",
  "translatedText": "ہیلو",
  "sourceLanguage": "en",
  "targetLanguage": "ur"
}
```

**Response:**
```json
{ "success": true, "id": "uuid", "message": "Saved to favorites" }
```

---

### `DELETE /api/favorites/:id`

Remove a translation from favorites.

**Auth:** Required

**Response:**
```json
{ "success": true, "message": "Removed from favorites" }
```

---

## Error Codes

| Status | Meaning |
|--------|---------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request |
| 401 | Unauthorized |
| 422 | Validation Error |
| 429 | Rate Limited |
| 500 | Internal Server Error |
