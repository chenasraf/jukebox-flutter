import 'package:material_ui/material_ui.dart';

/// Hands the home shell's section navigators to widgets that open inner
/// pages from outside them, such as the account menu at the foot of the
/// rail, so those pages still open inside the section on screen, under the
/// player and the navigation.
class SectionNavigatorScope extends InheritedWidget {
  /// The navigator of the section showing, if it is built.
  final NavigatorState? Function() current;

  const SectionNavigatorScope({
    super.key,
    required this.current,
    required super.child,
  });

  @override
  bool updateShouldNotify(SectionNavigatorScope oldWidget) => false;
}

/// Where an inner page opened from [context] goes: the navigator of the
/// section showing when [context] is in the home shell, the nearest one
/// otherwise.
NavigatorState sectionNavigatorOf(BuildContext context) =>
    context.getInheritedWidgetOfExactType<SectionNavigatorScope>()?.current() ??
    Navigator.of(context);
