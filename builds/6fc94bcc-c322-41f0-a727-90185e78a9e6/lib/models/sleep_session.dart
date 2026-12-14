import 'dart:convert';

enum SleepStageType { deep, rem, light, awake }

class SleepStageSegment {
  const SleepStageSegment({
    required this.stage,
    required this.minutes,
  });

  final SleepStageType stage;
  final int minutes;

  Map<String, dynamic> toJson() => {
        'stage': stage.name,
        'minutes': minutes,
      };

  factory SleepStageSegment.fromJson(Map<String, dynamic> json) {
    return SleepStageSegment(
      stage: SleepStageType.values.firstWhere(
        (e) => e.name == json['stage'],
        orElse: () => SleepStageType.light,
      ),
      minutes: (json['minutes'] as num).toInt(),
    );
  }
}

class SleepSession {
  const SleepSession({
    required this.id,
    required this.bedtime,
    required this.wakeTime,
    required this.qualityScore,
    required this.soundscapeUsed,
    required this.notes,
    required this.stages,
  });

  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;
  final int qualityScore;
  final String soundscapeUsed;
  final String notes;
  final List<SleepStageSegment> stages;

  Duration get duration => wakeTime.difference(bedtime);

  int get totalMinutes => duration.inMinutes.clamp(0, 1440);

  String get formattedDuration {
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return '${hours}h ${mins.toString().padLeft(2, '0')}m';
  }

  int minutesForStage(SleepStageType target) {
    return stages
        .where((s) => s.stage == target)
        .fold(0, (sum, item) => sum + item.minutes);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bedtime': bedtime.toIso8601String(),
        'wakeTime': wakeTime.toIso8601String(),
        'qualityScore': qualityScore,
        'soundscapeUsed': soundscapeUsed,
        'notes': notes,
        'stages': stages.map((s) => s.toJson()).toList(),
      };

  factory SleepSession.fromJson(Map<String, dynamic> json) {
    return SleepSession(
      id: json['id'] as String,
      bedtime: DateTime.parse(json['bedtime'] as String),
      wakeTime: DateTime.parse(json['wakeTime'] as String),
      qualityScore: (json['qualityScore'] as num).toInt(),
      soundscapeUsed: json['soundscapeUsed'] as String? ?? 'None',
      notes: json['notes'] as String? ?? '',
      stages: (json['stages'] as List<dynamic>? ?? [])
          .map((e) => SleepStageSegment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static String encodeList(List<SleepSession> sessions) =>
      jsonEncode(sessions.map((s) => s.toJson()).toList());

  static List<SleepSession> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => SleepSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
