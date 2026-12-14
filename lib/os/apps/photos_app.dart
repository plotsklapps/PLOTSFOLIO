import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:motor/motor.dart';
import 'package:plotsfolio/data/portfolio_data.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';
import 'package:plotsfolio/os/liquid_glass.dart';
import 'package:plotsfolio/os/tap_target.dart';
import 'package:plotsfolio/state/analytics.dart';
import 'package:plotsfolio/state/x_gallery_state.dart';
import 'package:signals/signals_flutter.dart';

enum _PhotosFilter {
  all,
  photos,
  posts,
}

/// Shared `motor` tracks animating the Apple Photos fullscreen lightbox zoom.
final Track<double> _lightboxScaleTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 0.90,
  motion: AppleMotions.snappy,
  debugLabel: 'photosLightboxScale',
);
final Track<double> _lightboxOpacityTrack = Track<double>(
  const SingleMotionConverter(),
  initial: 0,
  motion: AppleMotions.snappy,
  debugLabel: 'photosLightboxOpacity',
);

/// Apple iOS 26 / iPadOS 26 Photos gallery backed by Jeremy's synced
/// `@plotsklapps` X posts in Cloud Firestore (`plotsklapps-dev/x_posts`).
///
/// Features an edge-to-edge photo grid (3 columns on iPhone Air, 5 columns on
/// iPad mini 8), a floating Liquid Glass filter bar (`All / Photos / Posts`),
/// and a `motor`-animated fullscreen viewer with swipe navigation and direct
/// links to each original post on X.
class IosPhotosApp extends SignalStatefulWidget {
  const IosPhotosApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  State<IosPhotosApp> createState() => _IosPhotosAppState();
}

class _IosPhotosAppState extends State<IosPhotosApp> {
  _PhotosFilter _filter = _PhotosFilter.all;
  int? _selectedIndex;
  int _lastViewedIndex = 0;
  PageController? _pageController;

  @override
  void initState() {
    super.initState();
    // Load posts on first open (no-op if already loaded or currently loading).
    if (!sGalleryLoadedOnce.value) {
      fetchGalleryPosts().ignore();
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  List<XGalleryPost> _filteredPosts(List<XGalleryPost> allPosts) {
    switch (_filter) {
      case _PhotosFilter.all:
        return allPosts;
      case _PhotosFilter.photos:
        return allPosts.where((XGalleryPost p) => p.hasMedia).toList();
      case _PhotosFilter.posts:
        return allPosts.where((XGalleryPost p) => !p.hasMedia).toList();
    }
  }

  void _openLightbox(int index, XGalleryPost post) {
    _pageController?.dispose();
    _pageController = PageController(initialPage: index);
    trackEvent(
      'photos_open_post',
      <String, Object>{
        'post_id': post.id,
        'has_media': post.hasMedia,
      },
    );
    setState(() {
      _selectedIndex = index;
      _lastViewedIndex = index;
    });
  }

  void _closeLightbox() {
    setState(() => _selectedIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final List<XGalleryPost> allPosts = sGalleryPosts.value;
    final bool isLoading = sGalleryLoading.value;
    final bool isLoadingMore = sGalleryLoadingMore.value;
    final bool hasMore = sGalleryHasMore.value;
    final String? error = sGalleryError.value;
    final List<XGalleryPost> visiblePosts = _filteredPosts(allPosts);
    final bool lightboxOpen =
        _selectedIndex != null && visiblePosts.isNotEmpty;
    final String itemWord =
        visiblePosts.length == 1 && !hasMore ? 'Item' : 'Items';

    return ColoredBox(
      color: ApplePalette.oledBlack,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Main Apple Photos Library grid layer.
          Column(
            children: <Widget>[
              IosAppHeader(
                title: 'Photos',
                isIpad: widget.isIpad,
                trailing: TapTarget(
                  onTap: () {
                    fetchGalleryPosts().ignore();
                  },
                  semanticsLabel: 'Refresh photos',
                  child: const Icon(
                    CupertinoIcons.arrow_clockwise,
                    size: 18,
                    color: ApplePalette.blue,
                  ),
                ),
              ),
              // Compact iOS Photos library subheader.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.isIpad ? 24 : 16,
                  0,
                  widget.isIpad ? 24 : 16,
                  10,
                ),
                child: Row(
                  children: <Widget>[
                    const Text(
                      'Library',
                      style: TextStyle(
                        color: ApplePalette.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '@plotsklapps',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ApplePalette.blueLight,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${visiblePosts.length}${hasMore ? '+' : ''} $itemWord',
                      style: const TextStyle(
                        color: ApplePalette.white60,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildBody(
                  visiblePosts: visiblePosts,
                  allCount: allPosts.length,
                  isLoading: isLoading,
                  isLoadingMore: isLoadingMore,
                  hasMore: hasMore,
                  error: error,
                ),
              ),
            ],
          ),

          // Floating iOS 26 Liquid Glass filter pill at the bottom.
          if (!lightboxOpen)
            Positioned(
              left: 0,
              right: 0,
              bottom: widget.isIpad ? 26 : 28,
              child: Center(
                child: _FilterPillBar(
                  selected: _filter,
                  onSelect: (_PhotosFilter next) {
                    trackEvent(
                      'photos_filter_change',
                      <String, Object>{'filter': next.name},
                    );
                    setState(() {
                      _filter = next;
                      _selectedIndex = null;
                    });
                  },
                ),
              ),
            ),

          // Fullscreen Apple Photos lightbox powered by `motor` springs.
          TrackBuilder(
            debugLabel: 'PhotosLightbox',
            animations: <TrackAnimation<Object>>[
              _lightboxScaleTrack(<TrackStep<double>>[
                TrackStep<double>.to(lightboxOpen ? 1 : 0.90),
              ]),
              _lightboxOpacityTrack(<TrackStep<double>>[
                TrackStep<double>.to(lightboxOpen ? 1 : 0),
              ]),
            ],
            builder: (
              BuildContext context,
              TrackValueReader value,
              Widget? child,
            ) {
              final double opacity = value(_lightboxOpacityTrack).clamp(0, 1);
              if (visiblePosts.isEmpty || (!lightboxOpen && opacity <= 0.01)) {
                return const SizedBox.shrink();
              }
              final int safeIndex =
                  (_selectedIndex ?? _lastViewedIndex)
                      .clamp(0, visiblePosts.length - 1);

              return IgnorePointer(
                ignoring: !lightboxOpen,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: value(_lightboxScaleTrack),
                    child: _FullscreenPhotoViewer(
                      isIpad: widget.isIpad,
                      posts: visiblePosts,
                      currentIndex: safeIndex,
                      pageController: _pageController ??
                          PageController(initialPage: safeIndex),
                      onPageChanged: (int i) {
                        setState(() {
                          _selectedIndex = i;
                          _lastViewedIndex = i;
                        });
                        // Prefetch the next page when swiping near the end.
                        if (hasMore && i >= visiblePosts.length - 5) {
                          loadMoreGalleryPosts().ignore();
                        }
                      },
                      onClose: _closeLightbox,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBody({
    required List<XGalleryPost> visiblePosts,
    required int allCount,
    required bool isLoading,
    required bool isLoadingMore,
    required bool hasMore,
    required String? error,
  }) {
    if (isLoading && allCount == 0) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CupertinoActivityIndicator(
              radius: 13,
              color: ApplePalette.white,
            ),
            SizedBox(height: 12),
            Text(
              'Loading @plotsklapps...',
              style: TextStyle(
                color: ApplePalette.white60,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      );
    }

    if (visiblePosts.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 72),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  CupertinoIcons.photo_on_rectangle,
                  size: 42,
                  color: Color(0x66FFFFFF),
                ),
                const SizedBox(height: 12),
                Text(
                  error ??
                      (allCount == 0
                          ? 'No synced X posts yet'
                          : 'No items in this filter'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ApplePalette.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  allCount == 0
                      ? 'Posts from @plotsklapps appear here automatically '
                          'once synced to Firestore.'
                      : 'Switch filter below to view all synced posts.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ApplePalette.white60,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                TapTarget(
                  onTap: () {
                    PortfolioLinks.open(PortfolioLinks.x).ignore();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: ApplePalette.blue,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'Visit @plotsklapps on X',
                      style: TextStyle(
                        color: ApplePalette.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Apple Photos tight square grid (3 columns on iPhone, 5 on iPad) with
    // automatic infinite-scroll lazy loading when approaching the bottom.
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (hasMore &&
            !isLoadingMore &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 320) {
          loadMoreGalleryPosts().ignore();
        }
        return false;
      },
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              widget.isIpad ? 12 : 2,
              0,
              widget.isIpad ? 12 : 2,
              hasMore || isLoadingMore ? 16 : 92,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.isIpad ? 5 : 3,
                crossAxisSpacing: widget.isIpad ? 3 : 2,
                mainAxisSpacing: widget.isIpad ? 3 : 2,
              ),
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  final XGalleryPost post = visiblePosts[index];
                  return _PhotoGridTile(
                    post: post,
                    onTap: () => _openLightbox(index, post),
                  );
                },
                childCount: visiblePosts.length,
              ),
            ),
          ),
          if (hasMore || isLoadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
                child: Center(
                  child: isLoadingMore
                      ? const CupertinoActivityIndicator(
                          radius: 11,
                          color: ApplePalette.white60,
                        )
                      : TapTarget(
                          onTap: () {
                            loadMoreGalleryPosts().ignore();
                          },
                          child: const Text(
                            'Load older posts',
                            style: TextStyle(
                              color: ApplePalette.blueLight,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PhotoGridTile extends StatelessWidget {
  const _PhotoGridTile({
    required this.post,
    required this.onTap,
  });

  final XGalleryPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String? coverUrl = post.coverImageUrl;

    return TapTarget(
      onTap: onTap,
      semanticsLabel: post.text.isNotEmpty ? post.text : 'X Post',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: coverUrl != null
            ? _buildMediaTile(coverUrl)
            : _buildTextCardTile(),
      ),
    );
  }

  Widget _buildMediaTile(String imageUrl) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (
            BuildContext context,
            Widget child,
            ImageChunkEvent? progress,
          ) {
            if (progress == null) return child;
            return const ColoredBox(
              color: ApplePalette.surfaceDark,
              child: Center(
                child: CupertinoActivityIndicator(
                  radius: 9,
                  color: ApplePalette.white60,
                ),
              ),
            );
          },
          errorBuilder: (_, __, ___) => _buildTextCardTile(),
        ),
        // Multi-photo badge (just like Apple Photos carousel indicator).
        if (post.mediaUrls.length > 1)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    CupertinoIcons.square_stack_fill,
                    size: 10,
                    color: ApplePalette.white,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${post.mediaUrls.length}',
                    style: const TextStyle(
                      color: ApplePalette.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Crisp dark-mode clipped X card tile for text-only posts.
  Widget _buildTextCardTile() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF1E2232),
            Color(0xFF12141C),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '@${post.authorHandle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ApplePalette.blueLight,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  CupertinoIcons.quote_bubble_fill,
                  size: 10,
                  color: ApplePalette.white50,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Expanded(
              child: Text(
                post.text,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ApplePalette.white90,
                  fontSize: 10.5,
                  height: 1.25,
                ),
              ),
            ),
            Text(
              formatPostDate(post.createdAt),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ApplePalette.white50,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating Liquid Glass filter bar matching iOS 26 Photos (`All / Photos /
/// Posts`).
class _FilterPillBar extends StatelessWidget {
  const _FilterPillBar({
    required this.selected,
    required this.onSelect,
  });

  final _PhotosFilter selected;
  final ValueChanged<_PhotosFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: 22,
      blurSigma: 24,
      tintColor: const Color(0xAA1D1F27),
      borderOpacity: 0.28,
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildSegment('All', _PhotosFilter.all),
          _buildSegment('Photos', _PhotosFilter.photos),
          _buildSegment('Posts', _PhotosFilter.posts),
        ],
      ),
    );
  }

  Widget _buildSegment(String label, _PhotosFilter value) {
    final bool isActive = selected == value;
    return TapTarget(
      onTap: () => onSelect(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? const Color(0x38FFFFFF) : const Color(0x00000000),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? ApplePalette.white : ApplePalette.white60,
            fontSize: 12.5,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Fullscreen Apple Photos viewer with horizontal swipe navigation, pinch-to-
/// zoom on images, tweet caption glass overlay, and one-tap "Open on X" button.
class _FullscreenPhotoViewer extends StatelessWidget {
  const _FullscreenPhotoViewer({
    required this.isIpad,
    required this.posts,
    required this.currentIndex,
    required this.pageController,
    required this.onPageChanged,
    required this.onClose,
  });

  final bool isIpad;
  final List<XGalleryPost> posts;
  final int currentIndex;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final XGalleryPost activePost = posts[currentIndex];

    return ColoredBox(
      color: ApplePalette.oledBlack,
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: formatPostDate(activePost.createdAt),
            isIpad: isIpad,
            backLabel: 'Photos',
            onBack: onClose,
            trailing: TapTarget(
              onTap: () {
                PortfolioLinks.open(Uri.parse(activePost.tweetUrl)).ignore();
              },
              semanticsLabel: 'Open post on X',
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'X',
                    style: TextStyle(
                      color: ApplePalette.blue,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    CupertinoIcons.arrow_up_right_square,
                    size: 16,
                    color: ApplePalette.blue,
                  ),
                ],
              ),
            ),
          ),
          // Swipeable fullscreen photo / X-card pager.
          Expanded(
            child: PageView.builder(
              controller: pageController,
              itemCount: posts.length,
              onPageChanged: onPageChanged,
              itemBuilder: (BuildContext context, int index) {
                final XGalleryPost post = posts[index];
                final String? coverUrl = post.coverImageUrl;

                if (coverUrl != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: InteractiveViewer(
                        maxScale: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            coverUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                _FullXPostCard(post: post),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isIpad ? 120 : 20,
                    ),
                    child: _FullXPostCard(post: post),
                  ),
                );
              },
            ),
          ),
          // Bottom Liquid Glass caption & link bar (shown for media posts so
          // the tweet text sits cleanly below the photo).
          Padding(
            padding: EdgeInsets.fromLTRB(
              isIpad ? 96 : 16,
              10,
              isIpad ? 96 : 16,
              isIpad ? 28 : 30,
            ),
            child: LiquidGlass(
              borderRadius: 20,
              blurSigma: 22,
              tintColor: const Color(0x991C1E26),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (activePost.hasMedia &&
                      activePost.text.isNotEmpty) ...<Widget>[
                    Text(
                      activePost.text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ApplePalette.white90,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '@${activePost.authorHandle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ApplePalette.blueLight,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (activePost.likeCount > 0) ...<Widget>[
                        const Icon(
                          CupertinoIcons.heart_fill,
                          size: 12,
                          color: Color(0xFFFF375F),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${activePost.likeCount}',
                          style: const TextStyle(
                            color: ApplePalette.white60,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        '${currentIndex + 1}/${posts.length}',
                        style: const TextStyle(
                          color: ApplePalette.white50,
                          fontSize: 12,
                          fontFeatures: ApplePalette.tabularFigures,
                        ),
                      ),
                      const SizedBox(width: 10),
                      TapTarget(
                        onTap: () {
                          PortfolioLinks.open(Uri.parse(activePost.tweetUrl))
                              .ignore();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: ApplePalette.blue,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'View on X',
                            style: TextStyle(
                              color: ApplePalette.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-size dark-mode X post card rendered in the fullscreen viewer for
/// text-only posts (or as an image fallback).
class _FullXPostCard extends StatelessWidget {
  const _FullXPostCard({required this.post});

  final XGalleryPost post;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF1F2333),
            Color(0xFF13151E),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x28FFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: <Color>[ApplePalette.blue, Color(0xFF5E5CE6)],
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'JH',
                  style: TextStyle(
                    color: ApplePalette.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Jeremy Huchshorn',
                    style: TextStyle(
                      color: ApplePalette.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '@${post.authorHandle}',
                    style: const TextStyle(
                      color: ApplePalette.white60,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            post.text,
            style: const TextStyle(
              color: ApplePalette.white,
              fontSize: 16.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            formatPostDate(post.createdAt),
            style: const TextStyle(
              color: ApplePalette.white50,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
