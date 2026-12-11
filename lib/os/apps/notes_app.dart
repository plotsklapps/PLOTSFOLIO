import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:signals/signals_flutter.dart';

/// Simple, authentic Apple Notes app where visitors can read Jeremy's notes,
/// edit them, or create a brand-new note right inside the phone/iPad.
class IosNotesApp extends SignalStatefulWidget {
  const IosNotesApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  State<IosNotesApp> createState() => _IosNotesAppState();
}

class _IosNotesAppState extends State<IosNotesApp> {
  static const Color _notesYellow = Color(0xFFFFD60A);

  String? _selectedNoteId;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isIpad && sNotes.value.isNotEmpty) {
      _selectNote(sNotes.value.first);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _selectNote(PortfolioNote note) {
    setState(() {
      _selectedNoteId = note.id;
      _titleController.text = note.title;
      _bodyController.text = note.body;
    });
  }

  void _createNewNote() {
    final String id = 'note_${DateTime.now().millisecondsSinceEpoch}';
    final PortfolioNote created = PortfolioNote(
      id: id,
      title: 'New Note',
      body: '',
      updatedLabel: 'Just now',
    );
    sNotes.value = <PortfolioNote>[created, ...sNotes.value];
    _selectNote(created);
  }

  void _saveCurrentEdits() {
    final String? id = _selectedNoteId;
    if (id == null) return;
    final String newTitle = _titleController.text.trim().isEmpty
        ? 'Untitled Note'
        : _titleController.text;
    final String newBody = _bodyController.text;

    sNotes.value = sNotes.value.map((PortfolioNote n) {
      if (n.id != id) return n;
      return n.copyWith(
        title: newTitle,
        body: newBody,
        updatedLabel: 'Edited',
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<PortfolioNote> notes = sNotes.value;
    final bool showingEditorOnPhone = !widget.isIpad && _selectedNoteId != null;

    return ColoredBox(
      color: const Color(0xFF141416),
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: showingEditorOnPhone ? '' : 'Notes',
            isIpad: widget.isIpad,
            accentColor: _notesYellow,
            backLabel: showingEditorOnPhone ? 'Notes' : 'Home',
            onBack: showingEditorOnPhone
                ? () => setState(() => _selectedNoteId = null)
                : null,
            trailing: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _createNewNote,
                child: const Icon(
                  CupertinoIcons.square_pencil,
                  size: 19,
                  color: _notesYellow,
                ),
              ),
            ),
          ),
          Expanded(
            child: widget.isIpad
                ? Row(
                    children: <Widget>[
                      SizedBox(
                        width: 310,
                        child: _buildList(notes),
                      ),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: Color(0x26FFFFFF),
                      ),
                      Expanded(child: _buildEditor()),
                    ],
                  )
                : showingEditorOnPhone
                    ? _buildEditor()
                    : _buildList(notes),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<PortfolioNote> notes) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final PortfolioNote note = notes[index];
        final bool selected = note.id == _selectedNoteId;
        final String preview = note.body.replaceAll('\n', ' ').trim();

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => _selectNote(note),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF3A3420)
                    : const Color(0xFF222226),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? _notesYellow.withValues(alpha: 0.65)
                      : const Color(0x14FFFFFF),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Text(
                        note.updatedLabel,
                        style: const TextStyle(
                          color: _notesYellow,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          preview.isEmpty ? 'No additional text' : preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0x99FFFFFF),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditor() {
    if (_selectedNoteId == null) {
      return const Center(
        child: Text(
          'Select a note or tap the compose icon',
          style: TextStyle(color: Color(0x88FFFFFF), fontSize: 14),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: <Widget>[
          TextField(
            controller: _titleController,
            onChanged: (_) => _saveCurrentEdits(),
            cursorColor: _notesYellow,
            style: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Title',
              hintStyle: TextStyle(color: Color(0x55FFFFFF)),
              isDense: true,
            ),
          ),
          const Divider(color: Color(0x1FFFFFFF), height: 20),
          Expanded(
            child: TextField(
              controller: _bodyController,
              onChanged: (_) => _saveCurrentEdits(),
              maxLines: null,
              expands: true,
              cursorColor: _notesYellow,
              style: const TextStyle(
                color: Color(0xE6FFFFFF),
                fontSize: 15,
                height: 1.5,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Start typing a note...',
                hintStyle: TextStyle(color: Color(0x55FFFFFF)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
