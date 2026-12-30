import { PORTFOLIO_LINKS } from '../../data/portfolio';
import { trackEvent } from '../../state/analytics';
import { sMessages } from '../../state/store';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

function escapeHtml(text: string): string {
  return text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
}

export function mountMessagesApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--messages';

  wrap.append(createAppHeader({ title: 'Jeremy Huchshorn' }));

  const subBanner = document.createElement('div');
  subBanner.className = 'msg-banner';
  subBanner.innerHTML = `
    <span class="msg-avatar"><img src="/brand/icon-p.png" alt="plotsklapps icon" /></span>
    <span class="msg-handle">plotsklapps · Alkmaar, NL</span>
  `;

  const thread = document.createElement('div');
  thread.className = 'app-scroll msg-thread';

  const chips = document.createElement('div');
  chips.className = 'msg-chips';
  chips.innerHTML = `
    <button type="button" class="msg-chip" data-action="email">
      <span class="msg-chip-icon">${ICONS.mail}</span>
      <span>Open Email</span>
    </button>
    <a class="msg-chip" href="${PORTFOLIO_LINKS.x}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.x}">
      <span class="msg-chip-icon">${ICONS.at}</span>
      <span>X @plotsklapps</span>
    </a>
    <a class="msg-chip" href="${PORTFOLIO_LINKS.github}" target="_blank" rel="me noopener noreferrer" data-track-url="${PORTFOLIO_LINKS.github}">
      <span class="msg-chip-icon">${ICONS.code}</span>
      <span>GitHub</span>
    </a>
  `;

  const form = document.createElement('form');
  form.className = 'msg-compose-wrap';
  form.innerHTML = `
    <div class="msg-compose">
      <input type="text" class="msg-input" placeholder="iMessage Jeremy..." aria-label="iMessage Jeremy" />
      <button type="submit" class="msg-send-btn" aria-label="Send message">${ICONS.arrowUp}</button>
    </div>
  `;

  const input = form.querySelector<HTMLInputElement>('.msg-input')!;

  const renderMessages = (): void => {
    const msgs = sMessages.value;
    thread.innerHTML = `<div class="msg-thread-inner">${msgs
      .map(
        (m) => `
          <div class="msg-row ${m.isFromVisitor ? 'msg-row--out' : 'msg-row--in'}">
            <div class="msg-bubble ${m.isFromVisitor ? 'msg-bubble--out' : 'msg-bubble--in'}">${escapeHtml(m.text)}</div>
          </div>
        `,
      )
      .join('')}</div>`;
    requestAnimationFrame(() => {
      thread.scrollTop = thread.scrollHeight;
    });
  };

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const text = input.value.trim();
    if (!text) return;

    trackEvent('messages_send');
    sMessages.value = [
      ...sMessages.value,
      { text, isFromVisitor: true, timeLabel: 'Delivered' },
      {
        text: 'Thanks for reaching out! Tap "Open Email" below to send this straight to my inbox, or ping me on X (@plotsklapps).',
        isFromVisitor: false,
        timeLabel: 'Jeremy',
      },
    ];
    input.value = '';
  });

  chips.addEventListener('click', (e) => {
    const target = e.target as HTMLElement;
    if (target.closest('[data-action="email"]')) {
      const visitorMsgs = sMessages.value.filter((m) => m.isFromVisitor);
      const body =
        visitorMsgs.length > 0
          ? visitorMsgs.map((m) => m.text).join('\n\n')
          : 'Hi Jeremy, I just visited your portfolio!';
      const mailto = `mailto:${PORTFOLIO_LINKS.emailAddress}?subject=${encodeURIComponent('Message via Plotsfolio')}&body=${encodeURIComponent(body)}`;
      trackEvent('external_link_click', {
        url: `mailto:${PORTFOLIO_LINKS.emailAddress}`,
      });
      window.location.href = mailto;
      return;
    }

    const link = target.closest<HTMLElement>('[data-track-url]');
    if (link?.dataset.trackUrl) {
      trackEvent('external_link_click', { url: link.dataset.trackUrl });
    }
  });

  renderMessages();
  const unsub = sMessages.subscribe(renderMessages);

  wrap.append(subBanner, thread, chips, form);
  root.append(wrap);
  return unsub;
}
