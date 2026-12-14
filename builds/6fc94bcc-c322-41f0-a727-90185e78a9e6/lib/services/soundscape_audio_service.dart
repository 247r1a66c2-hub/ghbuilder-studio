import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/soundscape.dart';

class SoundscapeAudioService extends ChangeNotifier {
  final Map<String, AudioPlayer> _players = {};
  Timer? _sleepTimer;
  Duration _remainingTimer = Duration.zero;
  int _selectedTimerMinutes = 30;
  bool _isPlaying = false;
  double _masterVolume = 0.85;

  List<SoundscapeChannel> _channels = const [
    SoundscapeChannel(
      id: 'rain',
      name: 'Pine Forest Rain',
      category: 'Nature',
      assetPath: 'assets/audio/pine_rain.mp3',
      description: 'Steady rainfall across evergreen needles',
      volume: 0.65,
      isActive: true,
    ),
    SoundscapeChannel(
      id: 'ocean',
      name: 'Midnight Ocean Surf',
      category: 'Water',
      assetPath: 'assets/audio/ocean_surf.mp3',
      description: 'Slow rolling tidal swell on dark stone',
      volume: 0.0,
    ),
    SoundscapeChannel(
      id: 'hearth',
      name: 'Cabin Hearth',
      category: 'Warmth',
      assetPath: 'assets/audio/cabin_hearth.mp3',
      description: 'Soft cedar wood crackle and low embers',
      volume: 0.35,
      isActive: true,
    ),
    SoundscapeChannel(
      id: 'brown',
      name: 'Deep Brown Noise',
      category: 'Frequency',
      assetPath: 'assets/audio/brown_noise.mp3',
      description: 'Low-pass warm noise for tinnitus and traffic masking',
      volume: 0.0,
    ),
    SoundscapeChannel(
      id: 'thunder',
      name: 'Distant Thunder',
      category: 'Nature',
      assetPath: 'assets/audio/distant_thunder.mp3',
      description: 'Sub-bass horizon rumble every 12 to 20 seconds',
      volume: 0.0,
    ),
    SoundscapeChannel(
      id: 'bowl',
      name: 'Tibetan Harmonic',
      category: 'Resonance',
      assetPath: 'assets/audio/singing_bowl.mp3',
      description: 'Gentle breath-paced acoustic overtones',
      volume: 0.0,
    ),
  ];

  static const List<SoundscapePreset> presets = [
    SoundscapePreset(
      id: 'rain_cabin',
      name: 'Rainy Timber Cabin',
      subtitle: 'Pine Rain · Cabin Hearth',
      channelVolumes: {'rain': 0.65, 'hearth': 0.35},
    ),
    SoundscapePreset(
      id: 'coastal_drift',
      name: 'Coastal Midnight Drift',
      subtitle: 'Ocean Surf · Deep Brown Noise',
      channelVolumes: {'ocean': 0.72, 'brown': 0.28},
    ),
    SoundscapePreset(
      id: 'storm_shelter',
      name: 'Distant Storm Shelter',
      subtitle: 'Pine Rain · Distant Thunder · Hearth',
      channelVolumes: {'rain': 0.6, 'thunder': 0.45, 'hearth': 0.3},
    ),
  ];

  List<SoundscapeChannel> get channels => List.unmodifiable(_channels);
  bool get isPlaying => _isPlaying;
  double get masterVolume => _masterVolume;
  int get selectedTimerMinutes => _selectedTimerMinutes;
  Duration get remainingTimer => _remainingTimer;

  String get activeMixSummary {
    final active = _channels.where((c) => c.isActive && c.volume > 0).toList();
    if (active.isEmpty) return 'Silent';
    return active.map((c) => c.name).join(' · ');
  }

  Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    for (final channel in _channels) {
      final player = AudioPlayer();
      await player.setLoopMode(LoopMode.one);
      _players[channel.id] = player;
    }
  }

  Future<void> togglePlay() async {
    _isPlaying = !_isPlaying;
    if (_isPlaying) {
      await _syncPlayers();
      if (_selectedTimerMinutes > 0 && _remainingTimer == Duration.zero) {
        startSleepTimer(_selectedTimerMinutes);
      }
    } else {
      for (final player in _players.values) {
        await player.pause();
      }
      _sleepTimer?.cancel();
    }
    notifyListeners();
  }

  Future<void> setChannelVolume(String id, double volume) async {
    _channels = _channels.map((channel) {
      if (channel.id != id) return channel;
      return channel.copyWith(
        volume: volume.clamp(0.0, 1.0),
        isActive: volume > 0.01,
      );
    }).toList();
    await _syncSinglePlayer(id);
    notifyListeners();
  }

  Future<void> setMasterVolume(double value) async {
    _masterVolume = value.clamp(0.0, 1.0);
    await _syncPlayers();
    notifyListeners();
  }

  Future<void> applyPreset(SoundscapePreset preset) async {
    _channels = _channels.map((channel) {
      final vol = preset.channelVolumes[channel.id] ?? 0.0;
      return channel.copyWith(volume: vol, isActive: vol > 0);
    }).toList();
    if (!_isPlaying) {
      _isPlaying = true;
    }
    await _syncPlayers();
    notifyListeners();
  }

  void startSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _selectedTimerMinutes = minutes;
    if (minutes <= 0) {
      _remainingTimer = Duration.zero;
      notifyListeners();
      return;
    }
    _remainingTimer = Duration(minutes: minutes);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingTimer.inSeconds <= 1) {
        timer.cancel();
        _remainingTimer = Duration.zero;
        if (_isPlaying) {
          await togglePlay();
        }
      } else {
        _remainingTimer -= const Duration(seconds: 1);
        // Gentle volume fade during final 30 seconds
        if (_remainingTimer.inSeconds <= 30) {
          final fadeFactor = _remainingTimer.inSeconds / 30.0;
          for (final channel in _channels) {
            final player = _players[channel.id];
            if (player != null && channel.isActive) {
              await player.setVolume(channel.volume * _masterVolume * fadeFactor);
            }
          }
        }
      }
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> _syncPlayers() async {
    for (final channel in _channels) {
      await _syncSinglePlayer(channel.id);
    }
  }

  Future<void> _syncSinglePlayer(String id) async {
    final channel = _channels.firstWhere((c) => c.id == id);
    final player = _players[id];
    if (player == null) return;

    await player.setVolume(channel.volume * _masterVolume);
    if (_isPlaying && channel.isActive && channel.volume > 0) {
      if (player.audioSource == null) {
        try {
          await player.setAsset(channel.assetPath);
        } catch (_) {
          // Asset audio files may not be bundled in template repository
          return;
        }
      }
      unawaited(player.play());
    } else {
      await player.pause();
    }
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    for (final player in _players.values) {
      player.dispose();
    }
    super.dispose();
  }
}
