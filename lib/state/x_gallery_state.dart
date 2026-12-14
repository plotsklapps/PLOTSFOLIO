import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:signals/signals_flutter.dart';

/// Number of posts fetched per page from Cloud Firestore.
///
/// The first 100 newest posts prefetch on app startup so Photos opens
/// instantaneously, while older posts lazy-load on demand as the visitor
/// scrolls further down.
const int kGalleryPageSize = 100;

/// Immutable representation of a synced `@plotsklapps` X post stored in
/// Cloud Firestore (`plotsklapps-dev/x_posts`).
class XGalleryPost {
  const XGalleryPost({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.tweetUrl,
    required this.authorHandle,
    required this.mediaUrls,
    required this.likeCount,
    required this.repostCount,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final String tweetUrl;
  final String authorHandle;
  final List<String> mediaUrls;
  final int likeCount;
  final int repostCount;

  /// True when the post contains at least one attached image/preview URL.
  bool get hasMedia => mediaUrls.isNotEmpty;

  /// Primary image URL shown in the Apple Photos grid tile, if available.
  String? get coverImageUrl => mediaUrls.isNotEmpty ? mediaUrls.first : null;
}

/// Base Firestore REST endpoint for the public read-only `x_posts` collection.
const String _firestorePostsBaseUrl =
    'https://firestore.googleapis.com/v1/projects/plotsklapps-dev'
    '/databases/(default)/documents/x_posts';

/// Cursor returned by Firestore for fetching the next older page of posts.
String? _nextPageToken;

/// Synced `@plotsklapps` posts currently loaded into the Apple Photos app.
final Signal<List<XGalleryPost>> sGalleryPosts = signal<List<XGalleryPost>>(
  const <XGalleryPost>[],
  options: const SignalOptions<List<XGalleryPost>>(name: 'sGalleryPosts'),
);

/// True during the initial load or manual refresh of the newest page.
final Signal<bool> sGalleryLoading = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sGalleryLoading'),
);

/// True while lazy-loading an additional page of older posts on scroll.
final Signal<bool> sGalleryLoadingMore = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sGalleryLoadingMore'),
);

/// True when Firestore still has older posts beyond what is loaded so far.
final Signal<bool> sGalleryHasMore = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sGalleryHasMore'),
);

/// Tracks whether at least one fetch attempt has completed.
final Signal<bool> sGalleryLoadedOnce = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sGalleryLoadedOnce'),
);

/// Non-null if the latest Firestore fetch encountered a network/HTTP error.
final Signal<String?> sGalleryError = signal<String?>(
  null,
  options: const SignalOptions<String?>(name: 'sGalleryError'),
);

/// Fetches the newest [kGalleryPageSize] posts from Cloud Firestore (newest
/// first) and resets pagination so older posts can lazy-load on scroll.
Future<void> fetchGalleryPosts() async {
  if (sGalleryLoading.value) return;

  sGalleryLoading.value = true;
  sGalleryError.value = null;

  try {
    final _GalleryPage? page = await _fetchFirestorePage();
    if (page == null) return;

    _nextPageToken = page.nextPageToken;
    sGalleryHasMore.value = page.nextPageToken != null;
    sGalleryPosts.value = page.posts;
  } on Exception {
    sGalleryError.value = 'Offline — could not reach gallery right now.';
  } finally {
    sGalleryLoading.value = false;
    sGalleryLoadedOnce.value = true;
  }
}

/// Lazy-loads the next [kGalleryPageSize] older posts using Firestore's
/// `nextPageToken` cursor when the visitor scrolls near the bottom.
Future<void> loadMoreGalleryPosts() async {
  final String? token = _nextPageToken;
  if (token == null || sGalleryLoading.value || sGalleryLoadingMore.value) {
    return;
  }

  sGalleryLoadingMore.value = true;
  try {
    final _GalleryPage? page = await _fetchFirestorePage(pageToken: token);
    if (page == null) return;

    _nextPageToken = page.nextPageToken;
    sGalleryHasMore.value = page.nextPageToken != null;

    // Deduplicate by post ID before appending.
    final Set<String> existingIds =
        sGalleryPosts.value.map((XGalleryPost p) => p.id).toSet();
    final List<XGalleryPost> fresh = page.posts
        .where((XGalleryPost p) => !existingIds.contains(p.id))
        .toList();

    if (fresh.isNotEmpty) {
      sGalleryPosts.value = <XGalleryPost>[...sGalleryPosts.value, ...fresh];
    }
  } on Exception {
    // Keep already-loaded posts intact if a background page load fails.
  } finally {
    sGalleryLoadingMore.value = false;
  }
}

class _GalleryPage {
  const _GalleryPage({
    required this.posts,
    required this.nextPageToken,
  });

  final List<XGalleryPost> posts;
  final String? nextPageToken;
}

/// Requests a single ordered page (`orderBy=createdAt desc`) from Firestore's
/// public REST API using the existing `http` package.
Future<_GalleryPage?> _fetchFirestorePage({String? pageToken}) async {
  final Uri uri = Uri.parse(_firestorePostsBaseUrl).replace(
    queryParameters: <String, String>{
      'pageSize': '$kGalleryPageSize',
      'orderBy': 'createdAt desc',
      if (pageToken != null) 'pageToken': pageToken,
    },
  );

  final http.Response response = await http.get(uri);
  if (response.statusCode != 200) {
    sGalleryError.value =
        'Could not load posts (HTTP ${response.statusCode})';
    return null;
  }

  final Object? decoded = jsonDecode(response.body);
  if (decoded is! Map<String, Object?>) {
    return const _GalleryPage(
      posts: <XGalleryPost>[],
      nextPageToken: null,
    );
  }

  final List<XGalleryPost> parsed = <XGalleryPost>[];
  final Object? rawDocs = decoded['documents'];
  if (rawDocs is List<Object?>) {
    for (final Object? entry in rawDocs) {
      final XGalleryPost? post = _parseFirestoreDocument(entry);
      if (post != null) {
        parsed.add(post);
      }
    }
  }

  final Object? rawNext = decoded['nextPageToken'];
  final String? nextToken =
      rawNext is String && rawNext.isNotEmpty ? rawNext : null;

  return _GalleryPage(posts: parsed, nextPageToken: nextToken);
}

/// Converts a single Firestore REST API document payload into an
/// [XGalleryPost], returning `null` if malformed.
XGalleryPost? _parseFirestoreDocument(Object? rawDoc) {
  if (rawDoc is! Map<String, Object?>) return null;
  final Object? fieldsObj = rawDoc['fields'];
  if (fieldsObj is! Map<String, Object?>) return null;

  final String fallbackId =
      (rawDoc['name'] as String? ?? '').split('/').last;
  final String id = _readString(fieldsObj['id']) ?? fallbackId;
  if (id.isEmpty) return null;

  final String authorHandle =
      _readString(fieldsObj['authorHandle']) ?? 'plotsklapps';
  final String text = _readString(fieldsObj['text']) ?? '';
  final String tweetUrl = _readString(fieldsObj['tweetUrl']) ??
      'https://x.com/$authorHandle/status/$id';
  final DateTime createdAt =
      _readTimestamp(fieldsObj['createdAt']) ?? DateTime.now();
  final List<String> mediaUrls = _readStringArray(fieldsObj['mediaUrls']);
  final int likeCount = _readInt(fieldsObj['likeCount']);
  final int repostCount = _readInt(fieldsObj['repostCount']);

  return XGalleryPost(
    id: id,
    text: text,
    createdAt: createdAt,
    tweetUrl: tweetUrl,
    authorHandle: authorHandle,
    mediaUrls: mediaUrls,
    likeCount: likeCount,
    repostCount: repostCount,
  );
}

String? _readString(Object? field) {
  if (field is Map<String, Object?>) {
    final Object? val = field['stringValue'];
    if (val is String) return val;
  }
  return null;
}

DateTime? _readTimestamp(Object? field) {
  if (field is Map<String, Object?>) {
    final Object? ts = field['timestampValue'] ?? field['stringValue'];
    if (ts is String) return DateTime.tryParse(ts)?.toLocal();
  }
  return null;
}

int _readInt(Object? field) {
  if (field is Map<String, Object?>) {
    final Object? raw = field['integerValue'];
    if (raw is String) return int.tryParse(raw) ?? 0;
    if (raw is int) return raw;
  }
  return 0;
}

List<String> _readStringArray(Object? field) {
  if (field is! Map<String, Object?>) return const <String>[];
  final Object? arrayVal = field['arrayValue'];
  if (arrayVal is! Map<String, Object?>) return const <String>[];
  final Object? values = arrayVal['values'];
  if (values is! List<Object?>) return const <String>[];

  final List<String> urls = <String>[];
  for (final Object? item in values) {
    final String? url = _readString(item);
    if (url != null && url.isNotEmpty) {
      urls.add(url);
    }
  }
  return urls;
}

const List<String> _shortMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a post date in clean English iOS Photos style (e.g. `Dec 14, 2026`).
String formatPostDate(DateTime dt) {
  return '${_shortMonths[dt.month - 1]} ${dt.day}, ${dt.year}';
}
