import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sleep_session.dart';

class SleepStorageService extends ChangeNotifier {
  static const String _sessionsKey = 'nocturne_sleep_sessions_v1';
  static const String _bedtimeHourKey = 'nocturne_bedtime_minutes';
  static const String _wakeHourKey = 'nocturne_wake_minutes';

  SharedPreferences? _prefs;
  List<SleepSession> _sessions = [];
  int _bedtimeMinutes = 23 * 60; // 23:00
  int _wakeMinutes = 7 * 60; // 07:00
  DateTime? _activeSessionStart;

  List<SleepSession> get sessions => List.unmodifiable(_sessions);
  int get bedtimeMinutes => _bedtimeMinutes;
  int get wakeMinutes => _wakeMinutes;
  DateTime? get activeSessionStart => _activeSessionStart;
  bool get isTracking => _activeSessionStart != null;

  int get targetDurationMinutes {
    var diff = _wakeMinutes - _bedtimeMinutes;
    if (diff <= 0) diff += 24 * 60;
    return diff;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _bedtimeMinutes = _prefs?.getInt(_bedtimeHourKey) ?? 23 * 60;
    _wakeMinutes = _prefs?.getInt(_wakeHourKey) ?? 7 * 60;

    final raw = _prefs?.getString(_sessionsKey);
    if (raw != null && raw.isNotEmpty) {
      _sessions = SleepSession.decodeList(raw);
    } else {
      _sessions = _seedDefaultHistory();
      await _persistSessions();
    }
    notifyListeners();
  }

  Future<void> updateSchedule({
    required int bedtimeMinutes,
    required int wakeMinutes,
  }) async {
    _bedtimeMinutes = bedtimeMinutes % (24 * 60);
    _wakeMinutes = wakeMinutes % (24 * 60);
    await _prefs?.setInt(_bedtimeHourKey, _bedtimeMinutes);
    await _prefs?.setInt(_wakeHourKey, _wakeMinutes);
    notifyListeners();
  }

  void startSleepSession() {
    _activeSessionStart = DateTime.now();
    notifyListeners();
  }

  Future<SleepSession?> stopAndSaveSession({
    required String soundscapeUsed,
    int qualityScore = 88,
    String notes = '',
  }) async {
    if (_activeSessionStart == null) return null;
    final start = _activeSessionStart!;
    final end = DateTime.now();
    final mins = end.difference(start).inMinutes.clamp(1, 720);

    final session = SleepSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      bedtime: start,
      wakeTime: end,
      qualityScore: qualityScore,
      soundscapeUsed: soundscapeUsed,
      notes: notes,
      stages: _estimateStages(mins),
    );

    _activeSessionStart = null;
    _sessions = [session, ..._sessions];
    await _persistSessions();
    notifyListeners();
    return session;
  }

  Future<void> addManualSession(SleepSession session) async {
    _sessions = [session, ..._sessions]
      ..sort((a, b) => b.bedtime.compareTo(a.bedtime));
    await _persistSessions();
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    _sessions = _sessions.where((s) => s.id != id).toList();
    await _persistSessions();
    notifyListeners();
  }

  Future<void> _persistSessions() async {
    await _prefs?.setString(_sessionsKey, SleepSession.encodeList(_sessions));
  }

  double get averageHoursLast7Days {
    final recent = _sessions.take(7).toList();
    if (recent.isEmpty) return 0;
    final totalMins = recent.fold<int>(0, (sum, s) => sum + s.totalMinutes);
    return (totalMins / recent.length) / 60.0;
  }

  int get averageScoreLast7Days {
    final recent = _sessions.take(7).toList();
    if (recent.isEmpty) return 0;
    final total = recent.fold<int>(0, (sum, s) => sum + s.qualityScore);
    return (total / recent.length).round();
  }

  List<SleepStageSegment> _estimateStages(int totalMinutes) {
    final deep = (totalMinutes * 0.22).round();
    final rem = (totalMinutes * 0.24).round();
    final awake = (totalMinutes * 0.04).round();
    final light = (totalMinutes - deep - rem - awake).clamp(0, totalMinutes);
    return [
      SleepStageSegment(stage: SleepStageType.light, minutes: (light * 0.35).round()),
      SleepStageSegment(stage: SleepStageType.deep, minutes: deep),
      SleepStageSegment(stage: SleepStageType.rem, minutes: (rem * 0.5).round()),
      SleepStageSegment(stage: SleepStageType.light, minutes: (light * 0.65).round()),
      SleepStageSegment(stage: SleepStageType.rem, minutes: (rem * 0.5).round()),
      SleepStageSegment(stage: SleepStageType.awake, minutes: awake),
    ];
  }

  List<SleepSession> _seedDefaultHistory() {
    final now = DateTime.now();
    return List.generate(5, (index) {
      final day = now.subtract(Duration(days: index + 1));
      final bed = DateTime(day.year, day.month, day.day, 23, 10 + index * 5);
      final wake = bed.add(Duration(hours: 7, minutes: 20 + (index % 3) * 18));
      return SleepSession(
        id: 'seed_$index',
        bedtime: bed,
        wakeTime: wake,
        qualityScore: 84 + (index % 4) * 3,
        soundscapeUsed: index.isEven ? 'Midnight Pine Rain' : 'Moonlit Ocean Cove',
        notes: 'Rested wake-up without mid-night interruption.',
        stages: _estimateStages(wake.difference(bed).inMinutes),
      );
    });
  }
}
