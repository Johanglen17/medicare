import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

import 'media_activity_tracker.dart';

/// Attach to a player for one recording. Dispose before changing recordings.
/// Set [allowBackground] only for players that intentionally play in background.
class TrackedAudioActivity with WidgetsBindingObserver {
  final AudioPlayer player;
  final String mediaId;
  final String title;
  final bool allowBackground;
  late MediaActivityTracker _tracker;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _foreground = true;
  bool _ended = false;

  TrackedAudioActivity({
    required this.player,
    required this.mediaId,
    required this.title,
    this.allowBackground = false,
  }) {
    _tracker = _newTracker();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _tracker.setForeground(_foreground || allowBackground);
    _subscriptions.add(player.positionStream.listen((_) => _sample()));
    _subscriptions.add(player.playerStateStream.listen((_) => _sample()));
    _subscriptions.add(player.durationStream.listen((_) => _sample()));
  }

  MediaActivityTracker _newTracker() => MediaActivityTracker(
    mediaId: Uri.encodeComponent(mediaId),
    title: title,
    kind: MediaKind.audio,
  );

  void _sample() {
    final state = player.processingState;
    if (_ended &&
        player.playing &&
        state == ProcessingState.ready &&
        player.position < (player.duration ?? Duration.zero)) {
      _tracker = _newTracker()..setForeground(_foreground || allowBackground);
      _ended = false;
    }
    if (_ended) return;
    _tracker.sample(
      position: player.position,
      duration: player.duration ?? Duration.zero,
      playing: player.playing,
      buffering: state != ProcessingState.ready,
      speed: player.speed,
    );
    if (state == ProcessingState.completed) {
      _tracker.close();
      _ended = true;
    }
  }

  /// Call immediately before an explicit seek.
  void beforeSeek() => _tracker.discontinuity();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _tracker.setForeground(_foreground || allowBackground);
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    if (!_ended) _tracker.close();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }
}
