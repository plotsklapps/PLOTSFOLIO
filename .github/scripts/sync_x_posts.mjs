// Zero-dependency Node 20+ script that syncs @plotsklapps posts from X API v2
// into Firebase Firestore (`plotsklapps-dev` -> `x_posts`).
//
// Required environment variables (configured as GitHub Repository Secrets):
//   - X_BEARER_TOKEN           : App-only Bearer Token from console.x.com
//   - FIREBASE_SERVICE_ACCOUNT : Raw JSON content of the Firebase Service Account
//
// Optional environment variables:
//   - X_USERNAME               : Defaults to "plotsklapps"
//   - TWEET_URL                : Optional single X post URL to import on demand
//   - MAX_RESULTS              : Number of recent posts to fetch (5..100, default 20)

import crypto from 'node:crypto';

const X_BEARER_TOKEN = process.env.X_BEARER_TOKEN?.trim();
const SERVICE_ACCOUNT_RAW = process.env.FIREBASE_SERVICE_ACCOUNT?.trim();
const X_USERNAME = (process.env.X_USERNAME || 'plotsklapps').trim();
const TWEET_URL = (process.env.TWEET_URL || '').trim();
const MAX_RESULTS = Math.min(
  100,
  Math.max(5, Number.parseInt(process.env.MAX_RESULTS || '20', 10) || 20),
);

if (!X_BEARER_TOKEN) {
  throw new Error('Missing X_BEARER_TOKEN secret.');
}
if (!SERVICE_ACCOUNT_RAW) {
  throw new Error('Missing FIREBASE_SERVICE_ACCOUNT secret.');
}

const serviceAccount = JSON.parse(SERVICE_ACCOUNT_RAW);
const PROJECT_ID = serviceAccount.project_id;
const FIRESTORE_BASE =
  `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

// ---------------------------------------------------------------------------
// 1. Authenticate to Google Cloud / Firestore via Service Account JWT (RS256)
// ---------------------------------------------------------------------------
function base64Url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replaceAll('+', '-')
    .replaceAll('/', '_')
    .replaceAll('=', '');
}

async function getGoogleAccessToken() {
  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const payload = base64Url(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: 'https://www.googleapis.com/auth/datastore',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    }),
  );

  const signingInput = `${header}.${payload}`;
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(signingInput);
  const signature = base64Url(signer.sign(serviceAccount.private_key));
  const assertion = `${signingInput}.${signature}`;

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });

  if (!res.ok) {
    throw new Error(`Google OAuth failed (${res.status}): ${await res.text()}`);
  }
  const data = await res.json();
  return data.access_token;
}

// ---------------------------------------------------------------------------
// 2. Firestore helpers (read latest stored tweet ID & upsert post documents)
// ---------------------------------------------------------------------------
async function getLatestStoredTweetId(accessToken) {
  const res = await fetch(`${FIRESTORE_BASE}/x_posts?pageSize=100`, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (!res.ok) {
    // Collection may not exist yet on first run.
    return null;
  }
  const data = await res.json();
  const docs = data.documents || [];
  let maxId = null;
  for (const doc of docs) {
    const id = doc.name?.split('/').pop();
    if (id && /^\d+$/.test(id)) {
      if (maxId === null || BigInt(id) > BigInt(maxId)) {
        maxId = id;
      }
    }
  }
  return maxId;
}

async function upsertPostToFirestore(accessToken, post) {
  const docUrl = `${FIRESTORE_BASE}/x_posts/${post.id}`;
  const body = {
    fields: {
      id: { stringValue: post.id },
      text: { stringValue: post.text },
      createdAt: { timestampValue: post.createdAt },
      tweetUrl: { stringValue: post.tweetUrl },
      authorHandle: { stringValue: post.authorHandle },
      mediaUrls: {
        arrayValue: {
          values: post.mediaUrls.map((url) => ({ stringValue: url })),
        },
      },
      likeCount: { integerValue: String(post.likeCount) },
      repostCount: { integerValue: String(post.repostCount) },
    },
  };

  const res = await fetch(docUrl, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    throw new Error(
      `Firestore upsert failed for ${post.id} (${res.status}): ${await res.text()}`,
    );
  }
}

// ---------------------------------------------------------------------------
// 3. X API v2 helpers (Bearer Token auth)
// ---------------------------------------------------------------------------
async function xFetch(pathAndQuery) {
  const res = await fetch(`https://api.x.com/2/${pathAndQuery}`, {
    headers: { Authorization: `Bearer ${X_BEARER_TOKEN}` },
  });
  if (!res.ok) {
    throw new Error(`X API error (${res.status}): ${await res.text()}`);
  }
  return res.json();
}

function normalizeTweet(tweet, mediaByKey, authorHandle) {
  const mediaKeys = tweet.attachments?.media_keys || [];
  const mediaUrls = [];

  for (const key of mediaKeys) {
    const item = mediaByKey.get(key);
    if (!item) continue;
    const url = item.url || item.preview_image_url;
    if (url) mediaUrls.push(url);
  }

  // Strip trailing t.co media links that X appends to photo posts.
  const cleanedText = (tweet.text || '')
    .replace(/\s*https:\/\/t\.co\/\w+$/g, '')
    .trim();

  return {
    id: tweet.id,
    text: cleanedText,
    createdAt: tweet.created_at || new Date().toISOString(),
    tweetUrl: `https://x.com/${authorHandle}/status/${tweet.id}`,
    authorHandle,
    mediaUrls,
    likeCount: tweet.public_metrics?.like_count ?? 0,
    repostCount: tweet.public_metrics?.retweet_count ?? 0,
  };
}

function extractTweetIdFromUrl(url) {
  const match = url.match(/status\/(\d+)/);
  return match ? match[1] : null;
}

// ---------------------------------------------------------------------------
// 4. Main sync execution
// ---------------------------------------------------------------------------
async function main() {
  const accessToken = await getGoogleAccessToken();
  const postsToSave = [];

  if (TWEET_URL) {
    // On-demand single post import from a pasted X URL.
    const tweetId = extractTweetIdFromUrl(TWEET_URL);
    if (!tweetId) {
      throw new Error(`Could not find a tweet ID in TWEET_URL: ${TWEET_URL}`);
    }
    const data = await xFetch(
      `tweets/${tweetId}` +
        '?expansions=attachments.media_keys' +
        '&media.fields=url,preview_image_url,type' +
        '&tweet.fields=created_at,text,public_metrics',
    );
    const mediaByKey = new Map(
      (data.includes?.media || []).map((m) => [m.media_key, m]),
    );
    if (data.data) {
      postsToSave.push(normalizeTweet(data.data, mediaByKey, X_USERNAME));
    }
  } else {
    // Incremental timeline sync for @plotsklapps (only new posts via since_id).
    const userRes = await xFetch(`users/by/username/${X_USERNAME}`);
    const userId = userRes.data?.id;
    if (!userId) {
      throw new Error(`Could not resolve X user ID for @${X_USERNAME}`);
    }

    const sinceId = await getLatestStoredTweetId(accessToken);
    const params = new URLSearchParams({
      max_results: String(MAX_RESULTS),
      exclude: 'retweets,replies',
      expansions: 'attachments.media_keys',
      'media.fields': 'url,preview_image_url,type',
      'tweet.fields': 'created_at,text,public_metrics',
    });
    if (sinceId) {
      params.set('since_id', sinceId);
      console.log(`Fetching new @${X_USERNAME} posts since tweet ${sinceId}...`);
    } else {
      console.log(`Initial sync: fetching latest ${MAX_RESULTS} @${X_USERNAME} posts...`);
    }

    const timeline = await xFetch(`users/${userId}/tweets?${params.toString()}`);
    const mediaByKey = new Map(
      (timeline.includes?.media || []).map((m) => [m.media_key, m]),
    );
    for (const tweet of timeline.data || []) {
      postsToSave.push(normalizeTweet(tweet, mediaByKey, X_USERNAME));
    }
  }

  for (const post of postsToSave) {
    await upsertPostToFirestore(accessToken, post);
  }

  console.log(`Synced ${postsToSave.length} post(s) to Firestore (${PROJECT_ID}/x_posts).`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
