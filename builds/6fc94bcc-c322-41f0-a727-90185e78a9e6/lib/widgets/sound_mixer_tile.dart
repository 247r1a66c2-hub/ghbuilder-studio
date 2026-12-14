import 'package:flutter/material.dart';

import '../models/soundscape.dart';
import '../theme/sleep_theme.dart';

class SoundMixerTile extends StatelessWidget {
  const SoundMixerTile({
    super.key,
    required this.channel,
    required this.onVolumeChanged,
  });

  final SoundscapeChannel channel;
  final ValueChanged<double> onVolumeChanged;

  @override
  Widget build(BuildContext context) {
    final pct = (channel.volume * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: channel.isActive
            ? SleepTheme.surfaceElevated
            : SleepTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: channel.isActive
              ? SleepTheme.moonAmber.withOpacity(0.35)
              : SleepTheme.borderHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${channel.category} · ${channel.description}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: SleepTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: channel.isActive
                      ? SleepTheme.moonAmber
                      : SleepTheme.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: SleepTheme.moonAmber,
              inactiveTrackColor: SleepTheme.midnightBg,
              thumbColor: SleepTheme.moonAmber,
              trackHeight: 4,
            ),
            child: Slider(
              value: channel.volume,
              onChanged: onVolumeChanged,
            ),
          ),
        ],
      ),
    );
  }
}
