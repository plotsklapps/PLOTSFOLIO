import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:signals/signals_flutter.dart';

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

/// Synced `@plotsklapps` posts displayed inside the Apple Photos app.
final Signal<List<XGalleryPost>> sGalleryPosts = signal<List<XGalleryPost>>(
  const <XGalleryPost>[],
  options: const SignalOptions<List<XGalleryPost>>(name: 'sGalleryPosts'),
);

/// True while fetching posts from Cloud Firestore.
final Signal<bool> sGalleryLoading = signal<bool>(
  false,
  options: const SignalOptions<bool>(name: 'sGalleryLoading'),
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

/// Fetches all synced X posts from Cloud Firestore via the public REST API
/// (using the existing `http` package — zero extra Firebase web SDK bloat).
Future<void> fetchGalleryPosts() async {
  if (sGalleryLoading.value) return;

  sGalleryLoading.value = true;
  sGalleryError.value = null;

  try {
    final List<XGalleryPost> parsed = <XGalleryPost>[];
    String? pageToken;

    // Paginate through Firestore REST results so full backfills (>100 posts)
    // all load cleanly into the Apple Photos gallery.
    do {
      final Uri uri = Uri.parse(_firestorePostsBaseUrl).replace(
        queryParameters: <String, String>{
          'pageSize': '300',
          if (pageToken != null) 'pageToken': pageToken,
        },
      );
      final http.Response response = await http.get(uri);
      if (response.statusCode != 200) {
        sGalleryError.value =
            'Could not load posts (HTTP ${response.statusCode})';
        return;
      }

      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, Object?>) break;

      final Object? rawDocs = decoded['documents'];
      if (rawDocs is List<Object?>) {
        for (final Object? entry in rawDocs) {
          final XGalleryPost? post = _parseFirestoreDocument(entry);
          if (post != null) {
            parsed.add(post);
          }
        }
      }

      final Object? nextToken = decoded['nextPageToken'];
      pageToken = nextToken is String && nextToken.isNotEmpty
          ? nextToken
          : null;
    } while (pageToken != null);

    // Newest posts first, just like the Apple Photos Library / Recents view.
    parsed.sort(
      (XGalleryPost a, XGalleryPost b) => b.createdAt.compareTo(a.createdAt),
    );
    sGalleryPosts.value = parsed;
  } on Exception {
    sGalleryError.value = 'Offline — could not reach gallery right now.';
  } finally {
    sGalleryLoading.value = false;
    sGalleryLoadedOnce.value = true;
  }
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
