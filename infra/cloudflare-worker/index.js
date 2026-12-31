/**
 * Free Cloudflare Worker for Wassal (Firebase Spark Plan Companion)
 *
 * Endpoints:
 *   POST /api/upload-sign   -> Signed Cloudinary upload params (requires valid Firebase ID token)
 *   POST /api/upload-r2     -> Authenticated direct upload to Cloudflare R2 (<= 2 MB, image allowlist)
 *   POST /api/notify        -> Admin-only FCM HTTP v1 broadcast / user notification
 *
 * Deploy with zero secrets in code:
 *   wrangler secret put FIREBASE_PROJECT_ID
 *   wrangler secret put CLOUDINARY_CLOUD_NAME
 *   wrangler secret put CLOUDINARY_API_KEY
 *   wrangler secret put CLOUDINARY_API_SECRET
 *   wrangler secret put FCM_SERVICE_ACCOUNT_JSON   (optional, for /api/notify)
 */

const ALLOWED_IMAGE_TYPES = new Set(['image/webp', 'image/jpeg', 'image/png']);
const MAX_IMAGE_BYTES = 2 * 1024 * 1024; // 2 MB
const JWKS_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';

let cachedJwks = null;
let cachedJwksExpiry = 0;

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Authorization, Content-Type',
      'Access-Control-Allow-Methods': 'POST, OPTIONS',
    },
  });
}

function base64UrlToUint8Array(input) {
  const padded = input.replace(/-/g, '+').replace(/_/g, '/');
  const bin = atob(padded.padEnd(padded.length + ((4 - (padded.length % 4)) % 4), '='));
  return Uint8Array.from(bin, (c) => c.charCodeAt(0));
}

async function getJwks() {
  if (cachedJwks && Date.now() < cachedJwksExpiry) return cachedJwks;
  const res = await fetch(JWKS_URL);
  if (!res.ok) throw new Error('Failed to fetch Firebase JWKS');
  const data = await res.json();
  cachedJwks = data.keys || [];
  cachedJwksExpiry = Date.now() + 60 * 60 * 1000;
  return cachedJwks;
}

async function verifyFirebaseIdToken(request, projectId) {
  const authHeader = request.headers.get('Authorization') || '';
  if (!authHeader.startsWith('Bearer ')) {
    throw new Error('Missing Bearer token');
  }
  const token = authHeader.slice(7).trim();
  const parts = token.split('.');
  if (parts.length !== 3) throw new Error('Malformed JWT');

  const header = JSON.parse(new TextDecoder().decode(base64UrlToUint8Array(parts[0])));
  const payload = JSON.parse(new TextDecoder().decode(base64UrlToUint8Array(parts[1])));
  const signature = base64UrlToUint8Array(parts[2]);
  const signingInput = new TextEncoder().encode(`${parts[0]}.${parts[1]}`);

  const jwks = await getJwks();
  const jwk = jwks.find((k) => k.kid === header.kid);
  if (!jwk) throw new Error('Unknown signing key');

  const cryptoKey = await crypto.subtle.importKey(
    'jwk',
    jwk,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['verify'],
  );

  const valid = await crypto.subtle.verify(
    'RSASSA-PKCS1-v1_5',
    cryptoKey,
    signature,
    signingInput,
  );
  if (!valid) throw new Error('Invalid token signature');

  const nowSec = Math.floor(Date.now() / 1000);
  if (payload.aud !== projectId) throw new Error('Invalid audience');
  if (payload.iss !== `https://securetoken.google.com/${projectId}`) {
    throw new Error('Invalid issuer');
  }
  if (!payload.sub || payload.exp <= nowSec || payload.iat > nowSec + 60) {
    throw new Error('Token expired or invalid');
  }
  return payload;
}

async function sha1Hex(text) {
  const digest = await crypto.subtle.digest('SHA-1', new TextEncoder().encode(text));
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

async function handleCloudinarySign(request, env, user) {
  const body = await request.json().catch(() => ({}));
  const folder = body.scope === 'avatar' ? `wassal/avatars/${user.sub}` : 'wassal/mosques';
  const timestamp = Math.floor(Date.now() / 1000);
  const allowedFormats = 'webp,jpg,jpeg,png';

  const toSign = `allowed_formats=${allowedFormats}&folder=${folder}&timestamp=${timestamp}${env.CLOUDINARY_API_SECRET}`;
  const signature = await sha1Hex(toSign);

  return json({
    cloudName: env.CLOUDINARY_CLOUD_NAME,
    apiKey: env.CLOUDINARY_API_KEY,
    timestamp,
    folder,
    allowedFormats,
    signature,
  });
}

async function handleR2Upload(request, env, user) {
  if (!env.IMAGES_BUCKET) {
    return json({ error: 'R2 bucket binding IMAGES_BUCKET not configured' }, 501);
  }
  const contentType = (request.headers.get('Content-Type') || '').split(';')[0].trim();
  if (!ALLOWED_IMAGE_TYPES.has(contentType)) {
    return json({ error: 'Unsupported image type' }, 415);
  }
  const contentLength = Number(request.headers.get('Content-Length') || 0);
  if (contentLength <= 0 || contentLength > MAX_IMAGE_BYTES) {
    return json({ error: 'Image must be between 1 byte and 2 MB' }, 413);
  }

  const ext = contentType === 'image/webp' ? 'webp' : contentType === 'image/png' ? 'png' : 'jpg';
  const key = `mosques/${user.sub}/${crypto.randomUUID()}.${ext}`;
  const bytes = await request.arrayBuffer();
  if (bytes.byteLength > MAX_IMAGE_BYTES) {
    return json({ error: 'Image exceeds 2 MB limit' }, 413);
  }

  await env.IMAGES_BUCKET.put(key, bytes, {
    httpMetadata: { contentType, cacheControl: 'public, max-age=31536000, immutable' },
  });

  return json({
    key,
    url: `${env.PUBLIC_R2_BASE_URL}/${key}`,
  }, 201);
}

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') return json({}, 204);
    if (request.method !== 'POST') return json({ error: 'Method not allowed' }, 405);

    const url = new URL(request.url);
    try {
      const user = await verifyFirebaseIdToken(request, env.FIREBASE_PROJECT_ID);

      if (url.pathname === '/api/upload-sign') {
        return await handleCloudinarySign(request, env, user);
      }
      if (url.pathname === '/api/upload-r2') {
        return await handleR2Upload(request, env, user);
      }
      if (url.pathname === '/api/notify') {
        // Strictly restrict broadcast/alert dispatch to Super Admin or claim
        const isSuperAdmin =
          user.admin === true ||
          user.sub === env.SUPER_ADMIN_UID;
        if (!isSuperAdmin) {
          return json({ error: 'Admin privileges required' }, 403);
        }
        return json({
          error: 'Wire FCM_SERVICE_ACCOUNT_JSON OAuth2 exchange to send HTTP v1 messages to topic wassal_all or admin_alerts_<uid>.',
        }, 501);
      }
      return json({ error: 'Not found' }, 404);
    } catch (err) {
      return json({ error: err?.message || 'Unauthorized' }, 401);
    }
  },
};
