import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Hands the home shell's section navigators to widgets that open inner
/// pages from outside them, such as the account menu at the foot of the
/// rail, so those pages still open inside the section on screen, under the
/// player and the navigation.
class SectionNavigatorScope extends InheritedWidget {
  /// The navigator of the section showing, if it is built.
  final NavigatorState? Function() current;

  /// The key of the section showing's navigator, for a page that needs to
  /// know when its own section is the one on screen: the others stay built
  /// while hidden.
  final ValueListenable<GlobalKey<NavigatorState>?>? showing;

  const SectionNavigatorScope({
    super.key,
    required this.current,
    this.showing,
    required super.child,
  });

  static SectionNavigatorScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SectionNavigatorScope>();

  @override
  bool updateShouldNotify(SectionNavigatorScope oldWidget) => false;
}

/// Where an inner page opened from [context] goes: the navigator of the
/// section showing when [context] is in the home shell, the nearest one
/// otherwise.
NavigatorState sectionNavigatorOf(BuildContext context) =>
    SectionNavigatorScope.maybeOf(context)?.current() ?? Navigator.of(context);
