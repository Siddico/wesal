# Wassal Free Cloudflare Worker (Spark Plan Companion)

Provides secure, zero-cost backend endpoints without needing Firebase Blaze:
1. **`POST /api/upload-sign`** — Generates signed **Cloudinary** upload params (verifies Firebase ID token; never exposes `CLOUDINARY_API_SECRET` in Flutter!).
2. **`POST /api/upload-r2`** — Authenticated direct upload to **Cloudflare R2** (`<= 2 MB`, `webp/jpeg/png` only, 10 GB free + unlimited free egress).
3. **`POST /api/notify`** — Admin-only hook (`admin === true` Firebase Custom Claim) ready for FCM HTTP v1 push notifications.

## Setup
```bash
npm install -g wrangler
wrangler login
wrangler secret put FIREBASE_PROJECT_ID
wrangler secret put CLOUDINARY_CLOUD_NAME
wrangler secret put CLOUDINARY_API_KEY
wrangler secret put CLOUDINARY_API_SECRET
wrangler deploy
```
