import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MediaKind { video, audio }

/// Converts a continuous position advance into elapsed listening or viewing
/// time. Large jumps are seeks and contribute no time.
int continuousWatchMs({
  required int advance,
  required int elapsed,
  required double speed,
}) {
  if (elapsed <= 0 ||
      elapsed >= 3000 ||
      advance <= 0 ||
      speed <= 0 ||
      advance > elapsed * speed + 350) {
    return 0;
  }
  return (advance / speed).round().clamp(0, elapsed);
}

/// A half-open interval of media position, in milliseconds.
class WatchedRange {
  final int start;
  final int end;
  const WatchedRange(this.start, this.end);

  Map<String, int> toMap() => {'start': start, 'end': end};

  static List<WatchedRange> merge(Iterable<WatchedRange> ranges) {
    final sorted = ranges.where((r) => r.end > r.start).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final result = <WatchedRange>[];
    for (final range in sorted) {
      if (result.isEmpty || range.start > result.last.end) {
        result.add(range);
      } else if (range.end > result.last.end) {
        result[result.length - 1] = WatchedRange(result.last.start, range.end);
      }
    }
    return result;
  }
}

/// Accepts playback samples from a player. Call [sample] on position changes,
/// [discontinuity] before seeks, and [setForeground] on lifecycle changes.
class MediaActivityTracker {
  final String mediaId;
  final String title;
  final MediaKind kind;
  final String? uid;
  final DateTime? lastLoginAt;
  final String sessionId;
  DateTime? _startedAt;
  final Stopwatch _clock = Stopwatch()..start();
  final List<WatchedRange> _ranges = [];
  final Map<String, int> _dailyMs = {};
  int? _lastPosition;
  int? _lastTick;
  int _lastSave = 0;
  int _watchMs = 0;
  int _durationMs = 0;
  int _positionMs = 0;
  bool _wasPlaying = false;
  bool _foreground = true;
  bool _finished = false;
  DateTime _lastActivity = DateTime.now();

  MediaActivityTracker({
    required this.mediaId,
    required this.title,
    required this.kind,
  }) : uid = FirebaseAuth.instance.currentUser?.uid,
       lastLoginAt = FirebaseAuth.instance.currentUser?.metadata.lastSignInTime,
       sessionId = FirebaseFirestore.instance.collection('users').doc().id;

  void setForeground(bool value) {
    if (_foreground == value) return;
    _foreground = value;
    discontinuity();
    if (!value) save();
  }

  void discontinuity() {
    _lastPosition = null;
    _lastTick = null;
    _wasPlaying = false;
  }

  void sample({
    required Duration position,
    required Duration duration,
    required bool playing,
    required bool buffering,
    double speed = 1,
  }) {
    if (_finished || uid == null) return;
    final pos = position.inMilliseconds.clamp(
      0,
      duration.inMilliseconds > 0 ? duration.inMilliseconds : 0,
    );
    _durationMs = duration.inMilliseconds;
    _positionMs = pos;
    final tick = _clock.elapsedMilliseconds;
    final active =
        _foreground && playing && !buffering && _durationMs > 0 && speed > 0;
    // State notifications may repeat a position between position updates.
    // Preserve the elapsed baseline until the position actually advances.
    if (active && _wasPlaying && pos == _lastPosition) return;
    if (active && _wasPlaying && _lastPosition != null && _lastTick != null) {
      final elapsed = tick - _lastTick!;
      final advance = pos - _lastPosition!;
      // Reject discontinuities, including jumps caused by seeking.
      final watched = continuousWatchMs(
        advance: advance,
        elapsed: elapsed,
        speed: speed,
      );
      if (watched > 0) {
        _startedAt ??= DateTime.now().subtract(Duration(milliseconds: watched));
        _watchMs += watched;
        final day = DateTime.now().toUtc().toIso8601String().substring(0, 10);
        _dailyMs[day] = (_dailyMs[day] ?? 0) + watched;
        _ranges.add(WatchedRange(_lastPosition!, pos));
        _lastActivity = DateTime.now();
      }
    }
    final stopped = _wasPlaying && !active;
    _wasPlaying = active;
    _lastPosition = active ? pos : null;
    _lastTick = active ? tick : null;
    if (_ranges.length > 100) {
      final merged = WatchedRange.merge(_ranges);
      _ranges
        ..clear()
        ..addAll(merged);
    }
    if ((stopped || tick - _lastSave >= 10000) && _watchMs > 0) save();
  }

  void save() {
    if (uid == null) {
      debugPrint('MediaAnalytics: save skipped - no authenticated user (media=$mediaId)');
      return;
    }
    if (_watchMs == 0) return;
    _lastSave = _clock.elapsedMilliseconds;
    final ranges = WatchedRange.merge(_ranges);
    debugPrint('MediaAnalytics: enqueue $_watchMs ms for media="$mediaId" kind=${kind.name} session=$sessionId');
    MediaActivityStore.instance.enqueue(uid!, sessionId, {
      'mediaId': mediaId,
      'title': title,
      'kind': kind.name,
      'durationMs': _durationMs,
      'watchMs': _watchMs,
      'positionMs': _positionMs,
      'dailyMs': Map<String, int>.from(_dailyMs),
      'ranges': ranges.map((r) => r.toMap()).toList(),
      'startedAt': (_startedAt ?? _lastActivity).millisecondsSinceEpoch,
      'lastActivityAt': _lastActivity.millisecondsSinceEpoch,
      'lastLoginAt': lastLoginAt?.millisecondsSinceEpoch,
    });
  }

  void close() {
    save();
    _finished = true;
    _clock.stop();
  }
}

/// Persists checkpoints locally until a Firestore transaction acknowledges
/// them. A session's cumulative values make retries idempotent.
class MediaActivityStore {
  MediaActivityStore._();
  static final instance = MediaActivityStore._();
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  Future<void> _local = Future.value();
  bool _syncing = false;
  Timer? _retry;

  void start() {
    _retry ??= Timer.periodic(const Duration(seconds: 10), (_) {
      final current = FirebaseAuth.instance.currentUser;
      if (current != null) sync(current.uid);
    });
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) return;
      sync(user.uid);
      final login = user.metadata.lastSignInTime;
      if (login != null) {
        FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'mediaTotals.lastLoginAt': Timestamp.fromDate(login)})
            .catchError(
              (Object e) => debugPrint('Login activity deferred: $e'),
            );
      }
    });
  }

  String _key(String uid) => 'media_pending_$uid';

  Future<Map<String, dynamic>> _read(String uid) async {
    final raw = await _prefs.getString(_key(uid));
    return raw == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  void enqueue(String uid, String id, Map<String, dynamic> data) {
    _local = _local
        .then<void>((_) async {
          final pending = await _read(uid);
          pending[id] = data;
          await _prefs.setString(_key(uid), jsonEncode(pending));
        })
        .catchError((Object e) {
          debugPrint('Could not save media checkpoint: $e');
        });
    _local.then((_) => sync(uid));
  }

  Future<void> sync(String uid) async {
    if (_syncing || FirebaseAuth.instance.currentUser?.uid != uid) return;
    _syncing = true;
    try {
      await _local;
      final pending = await _read(uid);
      for (final entry in pending.entries) {
        if (FirebaseAuth.instance.currentUser?.uid != uid) break;
        final data = Map<String, dynamic>.from(entry.value as Map);
        await _write(uid, entry.key, data);
        _local = _local.then((_) async {
          final latest = await _read(uid);
          if (jsonEncode(latest[entry.key]) == jsonEncode(data)) {
            latest.remove(entry.key);
            await _prefs.setString(_key(uid), jsonEncode(latest));
          }
        });
        await _local;
      }
    } catch (e) {
      debugPrint('Media checkpoint sync deferred: $e');
    } finally {
      _syncing = false;
    }
  }

  Future<void> _write(
    String uid,
    String sessionId,
    Map<String, dynamic> data,
  ) async {
    final db = FirebaseFirestore.instance;
    final user = db.collection('users').doc(uid);
    final session = user.collection('playbackSessions').doc(sessionId);
    final media = user
        .collection('mediaAnalytics')
        .doc('${data['kind']}_${data['mediaId']}');
    List<WatchedRange> ranges(dynamic value) => (value as List? ?? [])
        .map(
          (r) => WatchedRange(
            (r['start'] as num).toInt(),
            (r['end'] as num).toInt(),
          ),
        )
        .toList();
    try {
      await db.runTransaction((tx) async {
        final oldSession = await tx.get(session);
        final oldMedia = await tx.get(media);
        final previous = oldSession.data() ?? <String, dynamic>{};
        final previousMedia = oldMedia.data() ?? <String, dynamic>{};
        final watch = (data['watchMs'] as num).toInt();
        final delta = (watch - (previous['watchMs'] as num? ?? 0).toInt()).clamp(
          0,
          watch,
        );
        final sessionRanges = WatchedRange.merge([
          ...ranges(previous['ranges']),
          ...ranges(data['ranges']),
        ]);
        final allRanges = WatchedRange.merge([
          ...ranges(previousMedia['ranges']),
          ...sessionRanges,
        ]);
        final duration = (data['durationMs'] as num).toInt();
        int coverage(List<WatchedRange> rs) =>
            rs.fold(0, (total, r) => total + r.end - r.start);
        final completed =
            duration > 0 && coverage(sessionRanges) >= duration * .95;
        final newCompletion = completed && previous['completed'] != true;
        final isNew = !oldSession.exists;
        final kind = data['kind'] as String;
        final increment = FieldValue.increment;
        final activity = Timestamp.fromMillisecondsSinceEpoch(
          (data['lastActivityAt'] as num).toInt(),
        );
        final login = data['lastLoginAt'];
        tx.set(session, {
          ...data,
          'watchMs': watch.clamp(
            (previous['watchMs'] as num? ?? 0).toInt(),
            1 << 53,
          ),
          'ranges': sessionRanges.map((r) => r.toMap()).toList(),
          'completed': completed || previous['completed'] == true,
          'startedAt': Timestamp.fromMillisecondsSinceEpoch(
            (data['startedAt'] as num).toInt(),
          ),
          'lastActivityAt': activity,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        tx.set(media, {
          'mediaId': data['mediaId'],
          'title': data['title'],
          'kind': kind,
          'durationMs': duration,
          'watchSeconds': increment(delta / 1000),
          'plays': increment(isNew ? 1 : 0),
          'completions': increment(newCompletion ? 1 : 0),
          'ranges': allRanges.map((r) => r.toMap()).toList(),
          'completionPercent': duration > 0
              ? (coverage(allRanges) / duration * 100).clamp(0, 100)
              : 0,
          if (!oldMedia.exists) 'firstActivityAt': activity,
          'lastActivityAt': activity,
          'lastPositionMs': data['positionMs'],
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        tx.set(user, {
          'mediaTotals': {
            '${kind}WatchSeconds': increment(delta / 1000),
            '${kind}Plays': increment(isNew ? 1 : 0),
            if (kind == 'video')
              'uniqueVideos': increment(!oldMedia.exists ? 1 : 0),
            if (kind == 'video')
              'completedVideos': increment(newCompletion ? 1 : 0),
            'lastActivityAt': activity,
            if (login != null)
              'lastLoginAt': Timestamp.fromMillisecondsSinceEpoch(
                (login as num).toInt(),
              ),
          },
        }, SetOptions(merge: true));
      });
    } catch (e) {
      debugPrint('MediaAnalytics: Firestore write FAILED for media="${data['mediaId']}" kind="${data['kind']}" session=$sessionId: $e');
      rethrow;
    } finally {
      debugPrint('MediaAnalytics: write attempt finished for media="${data['mediaId']}" kind="${data['kind']}" session=$sessionId');
    }
  }
}

