import type { PortfolioNote } from '../../data/portfolio';
import { trackEvent } from '../../state/analytics';
import { sActiveApp, sFormFactor, sNotes } from '../../state/store';
import { ICONS } from '../icons';
import { createAppHeader } from './appHost';

function escapeHtml(text: string): string {
  return text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
}

export function mountNotesApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--notes';

  let selectedId: string | null =
    sFormFactor.value === 'ipadMini8' ? (sNotes.value[0]?.id ?? null) : null;

  const headerSlot = document.createElement('div');
  const body = document.createElement('div');
  body.className = 'notes-layout';

  const listPane = document.createElement('div');
  listPane.className = 'app-scroll notes-list';

  const editorPane = document.createElement('div');
  editorPane.className = 'notes-editor';
  editorPane.innerHTML = `
    <input type="text" class="notes-title-input" placeholder="Title" aria-label="Note title" />
    <div class="notes-divider"></div>
    <textarea class="notes-body-input" placeholder="Start typing a note..." aria-label="Note body"></textarea>
  `;

  const emptyEditor = document.createElement('div');
  emptyEditor.className = 'notes-empty';
  emptyEditor.textContent = 'Select a note or tap the compose icon';

  const titleInput = editorPane.querySelector<HTMLInputElement>(
    '.notes-title-input',
  )!;
  const bodyInput = editorPane.querySelector<HTMLTextAreaElement>(
    '.notes-body-input',
  )!;

  const syncHeader = (): void => {
    const isIpad = sFormFactor.value === 'ipadMini8';
    const showingEditorOnPhone = !isIpad && selectedId !== null;
    headerSlot.innerHTML = '';
    const header = createAppHeader({
      title: showingEditorOnPhone ? '' : 'Notes',
      accentColor: 'var(--apple-yellow)',
      backLabel: showingEditorOnPhone ? 'Notes' : 'Home',
      onBack: () => {
        if (showingEditorOnPhone) {
          selectedId = null;
          render();
        } else {
          sActiveApp.value = 'none';
        }
      },
      trailingHtml: `<button type="button" class="app-icon-btn" style="color:var(--apple-yellow)" data-new-note aria-label="Create note">${ICONS.compose}</button>`,
    });
    header.querySelector('[data-new-note]')?.addEventListener('click', () => {
      const created: PortfolioNote = {
        id: `note_${Date.now()}`,
        title: 'New Note',
        body: '',
        updatedLabel: 'Just now',
      };
      sNotes.value = [created, ...sNotes.value];
      trackEvent('notes_create');
      selectNote(created);
    });
    headerSlot.append(header);
  };

  const selectNote = (note: PortfolioNote): void => {
    selectedId = note.id;
    titleInput.value = note.title;
    bodyInput.value = note.body;
    render();
  };

  const saveEdits = (): void => {
    if (!selectedId) return;
    const id = selectedId;
    const title = titleInput.value.trim() || 'Untitled Note';
    const text = bodyInput.value;
    sNotes.value = sNotes.value.map((n) =>
      n.id === id ? { ...n, title, body: text, updatedLabel: 'Edited' } : n,
    );
    renderListOnly();
  };

  titleInput.addEventListener('input', saveEdits);
  bodyInput.addEventListener('input', saveEdits);

  const renderListOnly = (): void => {
    const notes = sNotes.value;
    listPane.innerHTML = notes
      .map((n) => {
        const active = n.id === selectedId;
        const preview = n.body.replace(/\s+/g, ' ').trim() || 'No additional text';
        return `<button type="button" class="note-card${active ? ' is-selected' : ''}" data-note-id="${n.id}">
          <div class="note-card-title">${escapeHtml(n.title)}</div>
          <div class="note-card-meta">
            <span class="note-card-time">${escapeHtml(n.updatedLabel)}</span>
            <span class="note-card-preview">${escapeHtml(preview)}</span>
          </div>
        </button>`;
      })
      .join('');
  };

  const render = (): void => {
    const isIpad = sFormFactor.value === 'ipadMini8';
    syncHeader();
    renderListOnly();

    body.innerHTML = '';
    if (isIpad) {
      body.classList.add('notes-layout--split');
      body.append(listPane, selectedId ? editorPane : emptyEditor);
    } else {
      body.classList.remove('notes-layout--split');
      body.append(selectedId ? editorPane : listPane);
    }
  };

  listPane.addEventListener('click', (e) => {
    const btn = (e.target as HTMLElement).closest<HTMLElement>('[data-note-id]');
    if (!btn?.dataset.noteId) return;
    const note = sNotes.value.find((n) => n.id === btn.dataset.noteId);
    if (note) selectNote(note);
  });

  if (selectedId) {
    const initial = sNotes.value.find((n) => n.id === selectedId);
    if (initial) {
      titleInput.value = initial.title;
      bodyInput.value = initial.body;
    }
  }

  render();
  const unsubForm = sFormFactor.subscribe(() => {
    if (sFormFactor.value === 'ipadMini8' && !selectedId && sNotes.value[0]) {
      selectNote(sNotes.value[0]);
    } else {
      render();
    }
  });

  wrap.append(headerSlot, body);
  root.append(wrap);
  return unsubForm;
}
