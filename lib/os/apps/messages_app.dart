import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';
import 'package:plotsfolio/state/os_state.dart';
import 'package:plotsfolio/utils/utils.dart';
import 'package:signals/signals_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// iOS iMessage-styled Contact app where visitors can compose a message
/// to Jeremy and launch an email or social DM with one tap.
class IosMessagesApp extends SignalStatefulWidget {
  const IosMessagesApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  State<IosMessagesApp> createState() => _IosMessagesAppState();
}

class _IosMessagesAppState extends State<IosMessagesApp> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final String text = _inputController.text.trim();
    if (text.isEmpty) return;

    sMessages.value = <ChatMessage>[
      ...sMessages.value,
      ChatMessage(
        text: text,
        isFromVisitor: true,
        timeLabel: 'Delivered',
      ),
      const ChatMessage(
        text: 'Thanks for reaching out! Tap "Open Email" below to send this '
            'straight to my inbox, or ping me on X (@plotsklapps).',
        isFromVisitor: false,
        timeLabel: 'Jeremy',
      ),
    ];

    _inputController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _launchEmail() async {
    final Iterable<ChatMessage> visitorMsgs =
        sMessages.value.where((ChatMessage m) => m.isFromVisitor);
    final String body = visitorMsgs.isNotEmpty
        ? visitorMsgs.map((ChatMessage m) => m.text).join('\n\n')
        : 'Hi Jeremy, I just visited your portfolio!';

    final Uri mailUri = Uri(
      scheme: 'mailto',
      path: 'hello@plotsklapps.dev',
      queryParameters: <String, String>{
        'subject': 'Message via Plotsfolio',
        'body': body,
      },
    );
    await launchUrl(mailUri);
  }

  @override
  Widget build(BuildContext context) {
    final List<ChatMessage> messages = sMessages.value;

    return ColoredBox(
      color: const Color(0xFF0B0C0F),
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: 'Jeremy Huchshorn',
            isIpad: widget.isIpad,
          ),
          // Contact avatar sub-banner.
          Container(
            padding: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0x1FFFFFFF)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[Color(0xFF0A84FF), Color(0xFF5E5CE6)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'JH',
                    style: TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'plotsklapps · Alkmaar, NL',
                  style: TextStyle(
                    color: Color(0x99FFFFFF),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          // Message thread.
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: widget.isIpad ? 660 : double.infinity,
                ),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  itemCount: messages.length,
                  itemBuilder: (BuildContext context, int index) {
                    final ChatMessage msg = messages[index];
                    return Align(
                      alignment: msg.isFromVisitor
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: msg.isFromVisitor
                              ? const Color(0xFF0A84FF)
                              : const Color(0xFF262629),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(
                              msg.isFromVisitor ? 18 : 5,
                            ),
                            bottomRight: Radius.circular(
                              msg.isFromVisitor ? 5 : 18,
                            ),
                          ),
                        ),
                        child: Text(
                          msg.text,
                          style: const TextStyle(
                            color: Color(0xFFFFFFFF),
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          // Quick external contact chips.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: <Widget>[
                _QuickContactChip(
                  icon: CupertinoIcons.mail_solid,
                  label: 'Open Email',
                  onTap: () {
                    _launchEmail().ignore();
                  },
                ),
                _QuickContactChip(
                  icon: CupertinoIcons.at,
                  label: 'X @plotsklapps',
                  onTap: () {
                    Utils.launchXURL().ignore();
                  },
                ),
                _QuickContactChip(
                  icon: CupertinoIcons.chevron_left_slash_chevron_right,
                  label: 'GitHub',
                  onTap: () {
                    Utils.launchGithubURL().ignore();
                  },
                ),
              ],
            ),
          ),
          // iMessage compose bar.
          Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              6,
              14,
              widget.isIpad ? 26 : 28,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: widget.isIpad ? 660 : double.infinity,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0x2BFFFFFF)),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        onSubmitted: (_) => _sendMessage(),
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 14.5,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'iMessage Jeremy...',
                          hintStyle: TextStyle(color: Color(0x66FFFFFF)),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _sendMessage,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Color(0xFF0A84FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.arrow_up,
                            size: 16,
                            color: Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickContactChip extends StatelessWidget {
  const _QuickContactChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2028),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x22FFFFFF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 13, color: const Color(0xFF479EFF)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
