import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/sleep_storage_service.dart';
import '../services/soundscape_audio_service.dart';
import '../theme/sleep_theme.dart';
import '../widgets/sleep_arc_dial.dart';

class TonightScreen extends StatefulWidget {
  const TonightScreen({super.key});

  @override
  State<TonightScreen> createState() => _TonightScreenState();
}

class _TonightScreenState extends State<TonightScreen> {
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final storage = context.read<SleepStorageService>();
      if (storage.activeSessionStart != null) {
        setState(() {
          _elapsed = DateTime.now().difference(storage.activeSessionStart!);
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatElapsed(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<SleepStorageService>();
    final audio = context.watch<SoundscapeAudioService>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Tonight',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        const Text(
          'Circadian schedule & ambient soundscape dock',
          style: TextStyle(color: SleepTheme.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 24),
        Center(
          child: SleepArcDial(
            bedtimeMinutes: storage.bedtimeMinutes,
            wakeMinutes: storage.wakeMinutes,
            isTracking: storage.isTracking,
            elapsedLabel: _formatElapsed(_elapsed),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _TimeAdjustButton(
                label: 'Bedtime',
                minutes: storage.bedtimeMinutes,
                onTap: () => _pickTime(context, true, storage),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TimeAdjustButton(
                label: 'Wake Target',
                minutes: storage.wakeMinutes,
                onTap: () => _pickTime(context, false, storage),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton.filled(
                  onPressed: audio.togglePlay,
                  style: IconButton.styleFrom(
                    backgroundColor: SleepTheme.moonAmber,
                    foregroundColor: SleepTheme.midnightBg,
                  ),
                  icon: Icon(audio.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ambient Soundscape Mix',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: SleepTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        audio.activeMixSummary,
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
                Text(
                  '${audio.selectedTimerMinutes}m fade',
                  style: const TextStyle(
                    fontSize: 12,
                    color: SleepTheme.moonAmber,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: storage.isTracking
                  ? SleepTheme.awakeCoral
                  : SleepTheme.moonAmber,
              foregroundColor: SleepTheme.midnightBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () async {
              if (storage.isTracking) {
                await storage.stopAndSaveSession(
                  soundscapeUsed: audio.activeMixSummary,
                );
                if (audio.isPlaying) {
                  await audio.togglePlay();
                }
              } else {
                storage.startSleepSession();
                if (!audio.isPlaying) {
                  await audio.togglePlay();
                }
              }
            },
            child: Text(
              storage.isTracking ? 'Wake Up & Save Sleep Log' : 'Start Sleep Session',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    bool isBedtime,
    SleepStorageService storage,
  ) async {
    final current = isBedtime ? storage.bedtimeMinutes : storage.wakeMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    final total = picked.hour * 60 + picked.minute;
    await storage.updateSchedule(
      bedtimeMinutes: isBedtime ? total : storage.bedtimeMinutes,
      wakeMinutes: isBedtime ? storage.wakeMinutes : total,
    );
  }
}

class _TimeAdjustButton extends StatelessWidget {
  const _TimeAdjustButton({
    required this.label,
    required this.minutes,
    required this.onTap,
  });

  final String label;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    final formatted =
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: SleepTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SleepTheme.borderHairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: SleepTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatted,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: SleepTheme.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
