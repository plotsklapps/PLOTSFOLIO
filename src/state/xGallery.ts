import { Store } from './store';

export const GALLERY_PAGE_SIZE = 100;

export interface XGalleryPost {
  id: string;
  text: string;
  createdAt: Date;
  tweetUrl: string;
  authorHandle: string;
  mediaUrls: string[];
  likeCount: number;
  repostCount: number;
  hasMedia: boolean;
  coverImageUrl: string | null;
}

export interface GalleryState {
  posts: XGalleryPost[];
  loading: boolean;
  loadingMore: boolean;
  hasMore: boolean;
  loadedOnce: boolean;
  error: string | null;
}

const FIRESTORE_POSTS_BASE_URL =
  'https://firestore.googleapis.com/v1/projects/plotsklapps-dev' +
  '/databases/(default)/documents/x_posts';

let nextPageToken: string | null = null;

export const sGallery = new Store<GalleryState>({
  posts: [],
  loading: false,
  loadingMore: false,
  hasMore: false,
  loadedOnce: false,
  error: null,
});

interface FirestoreField {
  stringValue?: string;
  timestampValue?: string;
  integerValue?: string | number;
  arrayValue?: { values?: FirestoreField[] };
}

interface FirestoreDoc {
  name?: string;
  fields?: Record<string, FirestoreField>;
}

function readString(field?: FirestoreField): string | null {
  return typeof field?.stringValue === 'string' ? field.stringValue : null;
}

function readTimestamp(field?: FirestoreField): Date | null {
  const raw = field?.timestampValue ?? field?.stringValue;
  if (typeof raw !== 'string') return null;
  const parsed = new Date(raw);
  return Number.isNaN(parsed.getTime()) ? null : parsed;
}

function readInt(field?: FirestoreField): number {
  const raw = field?.integerValue;
  if (typeof raw === 'number') return raw;
  if (typeof raw === 'string') {
    const n = Number.parseInt(raw, 10);
    return Number.isNaN(n) ? 0 : n;
  }
  return 0;
}

function readStringArray(field?: FirestoreField): string[] {
  const values = field?.arrayValue?.values;
  if (!Array.isArray(values)) return [];
  const out: string[] = [];
  for (const item of values) {
    const url = readString(item);
    if (url) out.push(url);
  }
  return out;
}

function parseDoc(doc: FirestoreDoc): XGalleryPost | null {
  const fields = doc.fields;
  if (!fields) return null;

  const fallbackId = (doc.name ?? '').split('/').pop() ?? '';
  const id = readString(fields.id) ?? fallbackId;
  if (!id) return null;

  const authorHandle = readString(fields.authorHandle) ?? 'plotsklapps';
  const text = readString(fields.text) ?? '';
  const tweetUrl =
    readString(fields.tweetUrl) ?? `https://x.com/${authorHandle}/status/${id}`;
  const createdAt = readTimestamp(fields.createdAt) ?? new Date();
  const mediaUrls = readStringArray(fields.mediaUrls);
  const likeCount = readInt(fields.likeCount);
  const repostCount = readInt(fields.repostCount);

  return {
    id,
    text,
    createdAt,
    tweetUrl,
    authorHandle,
    mediaUrls,
    likeCount,
    repostCount,
    hasMedia: mediaUrls.length > 0,
    coverImageUrl: mediaUrls[0] ?? null,
  };
}

async function fetchPage(
  pageToken?: string,
): Promise<{ posts: XGalleryPost[]; nextPageToken: string | null } | null> {
  const url = new URL(FIRESTORE_POSTS_BASE_URL);
  url.searchParams.set('pageSize', String(GALLERY_PAGE_SIZE));
  url.searchParams.set('orderBy', 'createdAt desc');
  if (pageToken) {
    url.searchParams.set('pageToken', pageToken);
  }

  const res = await fetch(url.toString());
  if (!res.ok) {
    sGallery.value = {
      ...sGallery.value,
      error: `Could not load posts (HTTP ${res.status})`,
    };
    return null;
  }

  const payload = (await res.json()) as {
    documents?: FirestoreDoc[];
    nextPageToken?: string;
  };

  const posts: XGalleryPost[] = [];
  if (Array.isArray(payload.documents)) {
    for (const doc of payload.documents) {
      const post = parseDoc(doc);
      if (post) posts.push(post);
    }
  }

  const token =
    typeof payload.nextPageToken === 'string' && payload.nextPageToken.length > 0
      ? payload.nextPageToken
      : null;

  return { posts, nextPageToken: token };
}

export async function fetchGalleryPosts(): Promise<void> {
  if (sGallery.value.loading) return;

  sGallery.value = {
    ...sGallery.value,
    loading: true,
    error: null,
  };

  try {
    const page = await fetchPage();
    if (!page) return;
    nextPageToken = page.nextPageToken;
    sGallery.value = {
      ...sGallery.value,
      posts: page.posts,
      hasMore: page.nextPageToken !== null,
      loading: false,
      loadedOnce: true,
      error: null,
    };
  } catch {
    sGallery.value = {
      ...sGallery.value,
      loading: false,
      loadedOnce: true,
      error: 'Offline — could not reach gallery right now.',
    };
  }
}

export async function loadMoreGalleryPosts(): Promise<void> {
  const token = nextPageToken;
  const cur = sGallery.value;
  if (!token || cur.loading || cur.loadingMore) return;

  sGallery.value = { ...cur, loadingMore: true };

  try {
    const page = await fetchPage(token);
    if (!page) return;
    nextPageToken = page.nextPageToken;
    const seen = new Set(sGallery.value.posts.map((p) => p.id));
    const fresh = page.posts.filter((p) => !seen.has(p.id));
    sGallery.value = {
      ...sGallery.value,
      posts: fresh.length > 0 ? [...sGallery.value.posts, ...fresh] : sGallery.value.posts,
      hasMore: page.nextPageToken !== null,
      loadingMore: false,
    };
  } catch {
    sGallery.value = { ...sGallery.value, loadingMore: false };
  }
}

const SHORT_MONTHS = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
] as const;

export function formatPostDate(dt: Date): string {
  return `${SHORT_MONTHS[dt.getMonth()]} ${dt.getDate()}, ${dt.getFullYear()}`;
}
