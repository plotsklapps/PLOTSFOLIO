import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:plotsfolio/state/os_state.dart';

/// Shared iOS/iPadOS navigation header for in-device apps.
class IosAppHeader extends StatelessWidget {
  const IosAppHeader({
    required this.title,
    required this.isIpad,
    this.accentColor = const Color(0xFF0A84FF),
    this.trailing,
    this.backLabel = 'Home',
    this.onBack,
    super.key,
  });

  final String title;
  final bool isIpad;
  final Color accentColor;
  final Widget? trailing;
  final String backLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        isIpad ? 40 : 54,
        14,
        10,
      ),
      child: Row(
        children: <Widget>[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack ?? () => sActiveApp.value = ActiveOsApp.none,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      CupertinoIcons.chevron_back,
                      size: 20,
                      color: accentColor,
                    ),
                    Text(
                      backLabel,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 16.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing ?? const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
