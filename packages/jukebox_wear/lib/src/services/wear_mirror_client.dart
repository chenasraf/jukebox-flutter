import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/wear_link_service.dart';
import 'package:jukebox_core/services/wear_mirror_service.dart';

/// The watch's half of the mirror: it says what it is looking at, asks for
/// what it needs, and lands what arrives.
///
/// Nothing here is a correctness precondition. Every snapshot only saves the
/// watch a request it could have made itself, so a client that never receives
/// one leaves the app exactly as correct — which is what lets a standalone
/// watch, an F-Droid watch and an out-of-range watch share this code path
/// rather than each needing a case.
class WearMirrorClient extends ChangeNotifier {
  WearMirrorClient._();

  static final WearMirrorClient instance = WearMirrorClient._();

  final _link = WearLinkService.instance;
  final _mirror = WearMirrorService.instance;

  StreamSubscription<WearLinkMessage>? _messages;

  /// The id of each scope the watch has open, by name — what the phone is
  /// told to mirror.
  final Map<String, int> _scopes = {};

  MirrorScopeReport _reported = const MirrorScopeReport();

  DateTime? _landedAt;

  /// When a snapshot last arrived, as opposed to when it was taken. What the
  /// read poll stretches against: an arrival says the phone is alive and
  /// pushing, which is the condition under which polling buys least.
  DateTime? get landedAt => _landedAt;

  /// When the newest snapshot was taken on the phone — the sync detail the
  /// account page reads.
  DateTime? get capturedAt => _mirror.lastCapturedAt;

  Future<void> start() async {
    if (_messages != null) return;
    if (!await _link.isAvailable()) return;
    _messages = _link.messages.listen(_onMessage);
    await reportScope();
    await requestMirror();
  }

  @override
  void dispose() {
    _messages?.cancel();
    _messages = null;
    super.dispose();
  }

  /// What the watch is reporting as open.
  MirrorScopeReport get scope => MirrorScopeReport(Map.unmodifiable(_scopes));

  /// Open [name] at [id], or close it with null, and tell the phone.
  void setScope(String name, int? id) {
    if (_scopes[name] == id) return;
    if (id == null) {
      _scopes.remove(name);
    } else {
      _scopes[name] = id;
    }
    unawaited(reportScope());
  }

  /// Take on [report] as the open scopes outright, without telling the phone —
  /// the caller reports once it is ready to wait for what comes back.
  void adoptScope(MirrorScopeReport report) {
    _scopes
      ..clear()
      ..addAll(report.scopes);
  }

  /// Tell the phone what to mirror. Sent on every scope change, because the
  /// phone cannot mirror what it does not know the watch is showing — and it
  /// fetches this scope on the watch's behalf even when it is not displaying
  /// it itself.
  Future<void> reportScope() async {
    final report = scope;
    // With nothing open there is nothing to mirror, and an empty report would
    // only make the phone fetch a scope that does not exist.
    if (report.isEmpty || report == _reported) return;
    if (await _link.send(WearMirrorService.scopeReportPath, report.toJson())) {
      _reported = report;
    }
  }

  /// Ask for the snapshots this scope needs. Sent on wake, when the watch has
  /// been off the link for however long the wrist was down.
  Future<void> requestMirror() async {
    // A request the phone cannot place is a fetch it will not make, so the
    // scope goes with it rather than relying on a report that may predate a
    // phone restart.
    await _link.send(WearMirrorService.mirrorRequestPath, scope.toJson());
  }

  /// Detach from the link and forget what was reported, so a test can start a
  /// second one against a different fake.
  @visibleForTesting
  Future<void> debugReset() async {
    await _messages?.cancel();
    _messages = null;
    _scopes.clear();
    _reported = const MirrorScopeReport();
    _landedAt = null;
  }

  void _onMessage(WearLinkMessage message) {
    if (message.delivery != WearLinkDelivery.channel) return;
    // A push already in flight when the unpair landed — the phone coalesces
    // for 800 ms — would write the account's data straight back into the
    // stores that were just emptied, and so would one arriving after the wearer
    // signed out here. The seed is unaffected: the credential is adopted
    // before the mirror is started.
    if (!AuthService.instance.isLoggedIn) return;
    if (!_mirror.land(message.path, message.data)) return;
    _landedAt = DateTime.now();
    notifyListeners();
  }
}
