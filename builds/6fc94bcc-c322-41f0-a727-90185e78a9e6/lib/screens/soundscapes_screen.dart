import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/soundscape_audio_service.dart';
import '../theme/sleep_theme.dart';
import '../widgets/sound_mixer_tile.dart';

class SoundscapesScreen extends StatelessWidget {
  const SoundscapesScreen({super.key});

  static const List<int> _timerChoices = [15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<SoundscapeAudioService>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soundscapes',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 2),
                const Text(
                  'Layer ambient acoustic channels',
                  style: TextStyle(color: SleepTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: audio.togglePlay,
              style: FilledButton.styleFrom(
                backgroundColor: SleepTheme.moonAmber,
                foregroundColor: SleepTheme.midnightBg,
              ),
              icon: Icon(audio.isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(audio.isPlaying ? 'Pause' : 'Play Mix'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Curated Night Presets',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: SleepTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SoundscapeAudioService.presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final preset = SoundscapeAudioService.presets[index];
              return InkWell(
                onTap: () => audio.applyPreset(preset),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 210,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: SleepTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: SleepTheme.borderHairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        preset.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: SleepTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preset.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SleepTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Sleep Fade-Out Timer',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: SleepTheme.textPrimary,
              ),
            ),
            if (audio.remainingTimer > Duration.zero)
              Text(
                '${audio.remainingTimer.inMinutes}m remaining',
                style: const TextStyle(
                  fontSize: 12,
                  color: SleepTheme.moonAmber,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: _timerChoices.map((mins) {
            final selected = audio.selectedTimerMinutes == mins;
            return ChoiceChip(
              label: Text('${mins}m'),
              selected: selected,
              selectedColor: SleepTheme.moonAmber.withOpacity(0.22),
              labelStyle: TextStyle(
                color: selected ? SleepTheme.moonAmber : SleepTheme.textSecondary,
              ),
              onSelected: (_) => audio.startSleepTimer(mins),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        ...audio.channels.map(
          (channel) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SoundMixerTile(
              channel: channel,
              onVolumeChanged: (val) => audio.setChannelVolume(channel.id, val),
            ),
          ),
        ),
      ],
    );
  }
}
