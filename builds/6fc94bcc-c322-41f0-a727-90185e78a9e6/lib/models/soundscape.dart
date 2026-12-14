class SoundscapeChannel {
  const SoundscapeChannel({
    required this.id,
    required this.name,
    required this.category,
    required this.assetPath,
    required this.description,
    this.volume = 0.0,
    this.isActive = false,
  });

  final String id;
  final String name;
  final String category;
  final String assetPath;
  final String description;
  final double volume;
  final bool isActive;

  SoundscapeChannel copyWith({
    double? volume,
    bool? isActive,
  }) {
    return SoundscapeChannel(
      id: id,
      name: name,
      category: category,
      assetPath: assetPath,
      description: description,
      volume: volume ?? this.volume,
      isActive: isActive ?? this.isActive,
    );
  }
}

class SoundscapePreset {
  const SoundscapePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.channelVolumes,
  });

  final String id;
  final String name;
  final String subtitle;
  final Map<String, double> channelVolumes;
}
