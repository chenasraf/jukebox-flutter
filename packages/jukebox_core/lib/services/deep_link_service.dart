import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/nav_section.dart';

/// A deferred navigation intent produced by a notification tap. The home
/// view consumes these and switches to the matching section.
class DeepLink {
  final NavSection section;

  /// The Nextcloud notification's object, when the link came from one — what
  /// a section opens once it is showing.
  final String? objectType;
  final String? objectId;

  const DeepLink({required this.section, this.objectType, this.objectId});

  /// Serialize to a compact string for notification payloads.
  String encode() => [section.id, objectType ?? '', objectId ?? ''].join(':');

  /// Parse a payload string. Returns null if invalid.
  static DeepLink? decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    final parts = payload.split(':');
    final section = NavSection.fromId(parts.first);
    if (section == null) return null;
    String? at(int i) =>
        parts.length > i && parts[i].isNotEmpty ? parts[i] : null;
    return DeepLink(
      section: section,
      objectType: at(1),
      // An object id may itself contain the separator.
      objectId: parts.length > 2
          ? at(2) == null
                ? null
                : parts.sublist(2).join(':')
          : null,
    );
  }
}

/// Singleton holding the most recent pending deep link. The home view
/// observes [pending] via [ValueListenable] and consumes it on navigation.
class DeepLinkService {
  DeepLinkService._();
  static final DeepLinkService instance = DeepLinkService._();

  final ValueNotifier<DeepLink?> pending = ValueNotifier(null);

  /// Schedule a deep link. Called from notification tap handlers.
  void push(DeepLink link) {
    pending.value = link;
  }

  /// Consume (and clear) the current pending link. Returns null if none.
  DeepLink? consume() {
    final link = pending.value;
    pending.value = null;
    return link;
  }
}
