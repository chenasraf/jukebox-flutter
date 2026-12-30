import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Opens search on Cmd+K or Ctrl+K while the screen [child] draws on is the
/// one in front.
///
/// Listens to the keyboard itself rather than through focus, so the keys work
/// with nothing focused, and from a text field as well.
class SearchShortcuts extends StatefulWidget {
  final VoidCallback? onSearch;
  final Widget child;

  const SearchShortcuts({
    super.key,
    required this.onSearch,
    required this.child,
  });

  static bool isSearchKey(KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.keyK) {
      return false;
    }
    final keyboard = HardwareKeyboard.instance;
    return (keyboard.isMetaPressed || keyboard.isControlPressed) &&
        !keyboard.isShiftPressed &&
        !keyboard.isAltPressed;
  }

  @override
  State<SearchShortcuts> createState() => _SearchShortcutsState();
}

class _SearchShortcutsState extends State<SearchShortcuts> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    final search = widget.onSearch;
    if (search == null || !SearchShortcuts.isSearchKey(event)) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    search();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
