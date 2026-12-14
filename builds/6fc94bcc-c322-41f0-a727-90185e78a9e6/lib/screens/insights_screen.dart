import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/sleep_storage_service.dart';
import '../theme/sleep_theme.dart';
import '../widgets/sleep_stage_chart.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<SleepStorageService>();
    final sessions = storage.sessions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Sleep Log',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        Text(
          '7-day average · ${storage.averageHoursLast7Days.toStringAsFixed(1)}h · ${storage.averageScoreLast7Days}% quality',
          style: const TextStyle(
            color: SleepTheme.textSecondary,
            fontSize: 13,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 20),
        if (sessions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No nights recorded yet. Start a sleep session from the Tonight tab.',
                style: TextStyle(color: SleepTheme.textSecondary),
              ),
            ),
          )
        else
          ...sessions.map((session) {
            final dateLabel = DateFormat('EEE, MMM d').format(session.bedtime);
            final bedClock = DateFormat('HH:mm').format(session.bedtime);
            final wakeClock = DateFormat('HH:mm').format(session.wakeTime);

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dateLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: SleepTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$bedClock – $wakeClock · ${session.soundscapeUsed}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: SleepTheme.textSecondary,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                session.formattedDuration,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: SleepTheme.moonAmber,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                '${session.qualityScore}% sleep quality',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: SleepTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SleepStageChart(session: session),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
