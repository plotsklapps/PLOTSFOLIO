import { PORTFOLIO_LINKS } from '../../data/portfolio';
import { trackEvent } from '../../state/analytics';
import {
  fetchGalleryPosts,
  formatPostDate,
  loadMoreGalleryPosts,
  sGallery,
  type XGalleryPost,
} from '../../state/xGallery';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

type PhotosFilter = 'all' | 'photos' | 'posts';

function escapeHtml(text: string): string {
  return text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
}

export function mountPhotosApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--oled photos-app';

  let filter: PhotosFilter = 'all';
  let lightboxIndex: number | null = null;

  if (!sGallery.value.loadedOnce) {
    void fetchGalleryPosts();
  }

  const header = createAppHeader({
    title: 'Photos',
    accentColor: 'var(--apple-blue)',
    trailingHtml: `<button type="button" class="app-icon-btn" style="color:var(--apple-blue)" data-refresh-photos aria-label="Refresh photos">${ICONS.refresh}</button>`,
  });
  header
    .querySelector('[data-refresh-photos]')
    ?.addEventListener('click', () => {
      void fetchGalleryPosts();
    });

  const subheader = document.createElement('div');
  subheader.className = 'photos-subheader';
  subheader.innerHTML = `
    <span class="photos-lib-title">Library</span>
    <span class="photos-handle">@plotsklapps</span>
    <span class="photos-count" data-photos-count></span>
  `;

  const scroller = document.createElement('div');
  scroller.className = 'app-scroll photos-scroll';

  const filterWrap = document.createElement('div');
  filterWrap.className = 'photos-filter-wrap';
  filterWrap.innerHTML = `
    <div class="liquid-glass photos-filter-pill" role="tablist" aria-label="Filter posts">
      <button type="button" class="photos-filter-btn is-active" data-filter="all" role="tab" aria-selected="true">All</button>
      <button type="button" class="photos-filter-btn" data-filter="photos" role="tab" aria-selected="false">Photos</button>
      <button type="button" class="photos-filter-btn" data-filter="posts" role="tab" aria-selected="false">Posts</button>
    </div>
  `;

  const lightbox = document.createElement('div');
  lightbox.className = 'photos-lightbox';
  lightbox.setAttribute('aria-hidden', 'true');

  const countEl = subheader.querySelector<HTMLElement>('[data-photos-count]')!;

  const getFiltered = (): XGalleryPost[] => {
    const all = sGallery.value.posts;
    if (filter === 'photos') return all.filter((p) => p.hasMedia);
    if (filter === 'posts') return all.filter((p) => !p.hasMedia);
    return all;
  };

  const renderGrid = (): void => {
    const state = sGallery.value;
    const visible = getFiltered();
    const word = visible.length === 1 && !state.hasMore ? 'Item' : 'Items';
    countEl.textContent = `${visible.length}${state.hasMore ? '+' : ''} ${word}`;

    if (state.loading && state.posts.length === 0) {
      scroller.innerHTML = `
        <div class="photos-empty">
          <div class="ios-spinner" aria-label="Loading"></div>
          <p>Loading @plotsklapps...</p>
        </div>
      `;
      return;
    }

    if (visible.length === 0) {
      const heading =
        state.error ??
        (state.posts.length === 0
          ? 'No synced X posts yet'
          : 'No items in this filter');
      const desc =
        state.posts.length === 0
          ? 'Posts from @plotsklapps appear here automatically once synced to Firestore.'
          : 'Switch filter below to view all synced posts.';
      scroller.innerHTML = `
        <div class="photos-empty">
          <div class="photos-empty-icon">${ICONS.photoFrame}</div>
          <h3>${escapeHtml(heading)}</h3>
          <p>${escapeHtml(desc)}</p>
          <a class="photos-visit-btn" href="${PORTFOLIO_LINKS.x}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.x}">Visit @plotsklapps on X</a>
        </div>
      `;
      return;
    }

    const tilesHtml = visible
      .map((post, idx) => {
        if (post.coverImageUrl) {
          return `
            <button type="button" class="photo-tile photo-tile--media" data-tile-idx="${idx}" aria-label="${escapeHtml(post.text || 'X Post')}">
              <img src="${escapeHtml(post.coverImageUrl)}" alt="${escapeHtml(post.text.slice(0, 80) || '@plotsklapps post')}" loading="lazy" decoding="async" />
              ${
                post.mediaUrls.length > 1
                  ? `<span class="photo-tile-multi"><span class="photo-tile-multi-icon">${ICONS.stack}</span>${post.mediaUrls.length}</span>`
                  : ''
              }
            </button>
          `;
        }
        return `
          <button type="button" class="photo-tile photo-tile--text" data-tile-idx="${idx}" aria-label="${escapeHtml(post.text || 'X Post')}">
            <span class="photo-text-head">
              <span class="photo-text-handle">@${escapeHtml(post.authorHandle)}</span>
              <span class="photo-text-quote">${ICONS.quote}</span>
            </span>
            <span class="photo-text-body">${escapeHtml(post.text)}</span>
            <span class="photo-text-date">${formatPostDate(post.createdAt)}</span>
          </button>
        `;
      })
      .join('');

    const footerHtml =
      state.hasMore || state.loadingMore
        ? `<div class="photos-load-more">
             ${
               state.loadingMore
                 ? '<div class="ios-spinner ios-spinner--sm"></div>'
                 : '<button type="button" class="photos-more-btn" data-load-more>Load older posts</button>'
             }
           </div>`
        : '';

    scroller.innerHTML = `<div class="photos-grid">${tilesHtml}</div>${footerHtml}`;
  };

  const renderLightbox = (): void => {
    const visible = getFiltered();
    if (lightboxIndex === null || visible.length === 0) {
      lightbox.classList.remove('is-open');
      lightbox.setAttribute('aria-hidden', 'true');
      filterWrap.style.display = '';
      return;
    }

    const safeIdx = Math.max(0, Math.min(lightboxIndex, visible.length - 1));
    lightboxIndex = safeIdx;
    const post = visible[safeIdx];
    filterWrap.style.display = 'none';

    const canPrev = safeIdx > 0;
    const canNext = safeIdx < visible.length - 1;

    if (sGallery.value.hasMore && safeIdx >= visible.length - 5) {
      void loadMoreGalleryPosts();
    }

    lightbox.innerHTML = `
      <header class="app-header">
        <button type="button" class="app-back-btn" style="color:var(--apple-blue)" data-lb-close>
          <span class="app-back-chev">${ICONS.chevronLeft}</span>
          <span>Photos</span>
        </button>
        <h2 class="app-header-title">${formatPostDate(post.createdAt)}</h2>
        <div class="app-header-trailing">
          <a class="lb-x-link" href="${escapeHtml(post.tweetUrl)}" target="_blank" rel="noopener noreferrer" data-track-url="${escapeHtml(post.tweetUrl)}" aria-label="Open post on X">
            <span>X</span>
            <span class="lb-x-ext">${ICONS.external}</span>
          </a>
        </div>
      </header>

      <div class="lb-stage" data-lb-stage>
        ${
          canPrev
            ? `<button type="button" class="lb-nav lb-nav--prev" data-lb-prev aria-label="Previous post">${ICONS.chevronLeft}</button>`
            : ''
        }
        ${
          post.coverImageUrl
            ? `<img class="lb-image" src="${escapeHtml(post.coverImageUrl)}" alt="${escapeHtml(post.text.slice(0, 120) || '@plotsklapps post')}" />`
            : `<article class="lb-text-card">
                 <div class="lb-text-head">
                   <span class="lb-avatar"><img src="/brand/icon-p.png" alt="plotsklapps icon" /></span>
                   <div>
                     <div class="lb-name">Jeremy Huchshorn</div>
                     <div class="lb-handle">@${escapeHtml(post.authorHandle)}</div>
                   </div>
                 </div>
                 <p class="lb-text-content">${escapeHtml(post.text)}</p>
                 <div class="lb-text-date">${formatPostDate(post.createdAt)}</div>
               </article>`
        }
        ${
          canNext
            ? `<button type="button" class="lb-nav lb-nav--next" data-lb-next aria-label="Next post">${ICONS.chevronRight}</button>`
            : ''
        }
      </div>

      <div class="lb-caption-wrap">
        <div class="liquid-glass lb-caption">
          ${
            post.hasMedia && post.text
              ? `<p class="lb-caption-text">${escapeHtml(post.text)}</p>`
              : ''
          }
          <div class="lb-caption-meta">
            <span class="lb-caption-handle">@${escapeHtml(post.authorHandle)}</span>
            <span class="lb-caption-stats">
              ${post.likeCount > 0 ? `<span class="lb-stat"><span class="lb-stat-icon">${ICONS.heart}</span>${post.likeCount}</span>` : ''}
              ${post.repostCount > 0 ? `<span class="lb-stat"><span class="lb-stat-icon">${ICONS.repost}</span>${post.repostCount}</span>` : ''}
              <a class="lb-open-pill" href="${escapeHtml(post.tweetUrl)}" target="_blank" rel="noopener noreferrer" data-track-url="${escapeHtml(post.tweetUrl)}">Open on X</a>
            </span>
          </div>
        </div>
      </div>
    `;

    lightbox.setAttribute('aria-hidden', 'false');
    requestAnimationFrame(() => lightbox.classList.add('is-open'));
  };

  // Infinite scroll trigger inside the Photos container.
  scroller.addEventListener(
    'scroll',
    () => {
      const state = sGallery.value;
      if (!state.hasMore || state.loadingMore) return;
      const distFromBottom =
        scroller.scrollHeight - scroller.scrollTop - scroller.clientHeight;
      if (distFromBottom < 320) {
        void loadMoreGalleryPosts();
      }
    },
    { passive: true },
  );

  scroller.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    const tracked = target.closest<HTMLElement>('[data-track-url]');
    if (tracked?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: tracked.dataset.trackUrl });
      return;
    }
    if (target.closest('[data-load-more]')) {
      void loadMoreGalleryPosts();
      return;
    }
    const tile = target.closest<HTMLElement>('[data-tile-idx]');
    if (tile?.dataset.tileIdx !== undefined) {
      const idx = Number(tile.dataset.tileIdx);
      const visible = getFiltered();
      const post = visible[idx];
      if (post) {
        lightboxIndex = idx;
        trackEvent('photos_open_post', {
          post_id: post.id,
          has_media: post.hasMedia,
        });
        renderLightbox();
      }
    }
  });

  filterWrap.addEventListener('click', (e) => {
    const btn = (e.target as HTMLElement).closest<HTMLElement>('[data-filter]');
    if (!btn?.dataset.filter) return;
    const next = btn.dataset.filter as PhotosFilter;
    if (next === filter) return;
    filter = next;
    lightboxIndex = null;
    trackEvent('photos_filter_change', { filter: next });
    filterWrap
      .querySelectorAll<HTMLElement>('[data-filter]')
      .forEach((el) => {
        const active = el.dataset.filter === next;
        el.classList.toggle('is-active', active);
        el.setAttribute('aria-selected', String(active));
      });
    renderGrid();
    renderLightbox();
  });

  lightbox.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    if (target.closest('[data-lb-close]')) {
      lightboxIndex = null;
      renderLightbox();
      return;
    }
    if (target.closest('[data-lb-prev]') && lightboxIndex !== null) {
      lightboxIndex = Math.max(0, lightboxIndex - 1);
      renderLightbox();
      return;
    }
    if (target.closest('[data-lb-next]') && lightboxIndex !== null) {
      lightboxIndex = lightboxIndex + 1;
      renderLightbox();
      return;
    }
    const tracked = target.closest<HTMLElement>('[data-track-url]');
    if (tracked?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: tracked.dataset.trackUrl });
    }
  });

  // Swipe left/right inside fullscreen lightbox.
  let swipeStartX = 0;
  lightbox.addEventListener('pointerdown', (e) => {
    swipeStartX = e.clientX;
  });
  lightbox.addEventListener('pointerup', (e) => {
    if (lightboxIndex === null) return;
    const dx = e.clientX - swipeStartX;
    if (Math.abs(dx) > 55) {
      const visible = getFiltered();
      if (dx < 0 && lightboxIndex < visible.length - 1) {
        lightboxIndex += 1;
        renderLightbox();
      } else if (dx > 0 && lightboxIndex > 0) {
        lightboxIndex -= 1;
        renderLightbox();
      }
    }
  });

  const onKeyDown = (e: KeyboardEvent): void => {
    if (lightboxIndex === null) return;
    const visible = getFiltered();
    if (e.key === 'ArrowRight' && lightboxIndex < visible.length - 1) {
      lightboxIndex += 1;
      renderLightbox();
    } else if (e.key === 'ArrowLeft' && lightboxIndex > 0) {
      lightboxIndex -= 1;
      renderLightbox();
    }
  };
  window.addEventListener('keydown', onKeyDown);

  renderGrid();
  const unsub = sGallery.subscribe(() => {
    renderGrid();
    if (lightboxIndex !== null) renderLightbox();
  });

  wrap.append(header, subheader, scroller, filterWrap, lightbox);
  root.append(wrap);

  return () => {
    unsub();
    window.removeEventListener('keydown', onKeyDown);
  };
}
