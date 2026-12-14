import 'package:flutter/material.dart';

import '../models/sleep_session.dart';
import '../theme/sleep_theme.dart';

class SleepStageChart extends StatelessWidget {
  const SleepStageChart({
    super.key,
    required this.session,
  });

  final SleepSession session;

  @override
  Widget build(BuildContext context) {
    final total = session.stages.fold<int>(0, (sum, s) => sum + s.minutes);
    if (total == 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 20,
            child: Row(
              children: session.stages.map((segment) {
                return Expanded(
                  flex: segment.minutes.clamp(1, 500),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    color: _colorForStage(segment.stage),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _StageStat(
              label: 'Deep',
              minutes: session.minutesForStage(SleepStageType.deep),
              color: SleepTheme.deepSlateBlue,
            ),
            _StageStat(
              label: 'REM',
              minutes: session.minutesForStage(SleepStageType.rem),
              color: SleepTheme.remIndigo,
            ),
            _StageStat(
              label: 'Light',
              minutes: session.minutesForStage(SleepStageType.light),
              color: SleepTheme.lightMist,
            ),
            _StageStat(
              label: 'Awake',
              minutes: session.minutesForStage(SleepStageType.awake),
              color: SleepTheme.awakeCoral,
            ),
          ],
        ),
      ],
    );
  }

  Color _colorForStage(SleepStageType stage) {
    switch (stage) {
      case SleepStageType.deep:
        return SleepTheme.deepSlateBlue;
      case SleepStageType.rem:
        return SleepTheme.remIndigo;
      case SleepStageType.light:
        return SleepTheme.lightMist;
      case SleepStageType.awake:
        return SleepTheme.awakeCoral;
    }
  }
}

class _StageStat extends StatelessWidget {
  const _StageStat({
    required this.label,
    required this.minutes,
    required this.color,
  });

  final String label;
  final int minutes;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final text = h > 0 ? '${h}h ${m}m' : '${m}m';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(
          '$label · $text',
          style: const TextStyle(
            fontSize: 12,
            color: SleepTheme.textSecondary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
