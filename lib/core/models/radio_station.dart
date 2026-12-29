class RadioStation {
  const RadioStation({
    required this.id,
    required this.name,
    required this.shortName,
    required this.network,
    required this.frequency,
    required this.band,
    required this.city,
    required this.region,
    required this.tagline,
    required this.streamUrl,
    this.state = 'RS',
    this.group = 'Grupo RBS',
    this.genre = 'Pop/Rock',
    this.backupUrls = const <String>[],
    this.radioBrowserUuid = '',
    this.codec = 'AAC HLS',
    this.presetSlot,
  });

  final String id;
  final String name;
  final String shortName;
  final String network;
  final String state;
  final String group;
  final String genre;
  final String frequency;
  final String band;
  final String city;
  final String region;
  final String tagline;
  final String streamUrl;
  final List<String> backupUrls;
  final String radioBrowserUuid;
  final String codec;
  final int? presetSlot;

  double get frequencyMhz => double.tryParse(frequency) ?? 93.7;

  List<String> get allStreamUrls => <String>[
        streamUrl,
        ...backupUrls.where((url) => url.trim().isNotEmpty && url != streamUrl),
      ];

  RadioStation copyWith({
    String? streamUrl,
    List<String>? backupUrls,
    int? presetSlot,
  }) {
    return RadioStation(
      id: id,
      name: name,
      shortName: shortName,
      network: network,
      state: state,
      group: group,
      genre: genre,
      frequency: frequency,
      band: band,
      city: city,
      region: region,
      tagline: tagline,
      streamUrl: streamUrl ?? this.streamUrl,
      backupUrls: backupUrls ?? this.backupUrls,
      radioBrowserUuid: radioBrowserUuid,
      codec: codec,
      presetSlot: presetSlot ?? this.presetSlot,
    );
  }

  factory RadioStation.fromJson(Map<String, dynamic> json) {
    final rawBackups = json['backupUrls'];
    final backups = rawBackups is List
        ? rawBackups.whereType<String>().where((u) => u.trim().isNotEmpty).toList()
        : const <String>[];

    return RadioStation(
      id: (json['id'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? '').trim(),
      shortName: (json['shortName'] as String? ?? json['name'] as String? ?? '').trim(),
      network: (json['network'] as String? ?? 'RBS').trim(),
      state: (json['state'] as String? ?? 'RS').trim().toUpperCase(),
      group: (json['group'] as String? ?? 'Grupo RBS').trim(),
      genre: (json['genre'] as String? ?? 'Pop/Rock').trim(),
      frequency: (json['frequency'] as String? ?? '93.7').trim(),
      band: (json['band'] as String? ?? 'FM').trim(),
      city: (json['city'] as String? ?? 'Porto Alegre').trim(),
      region: (json['region'] as String? ?? 'RS').trim(),
      tagline: (json['tagline'] as String? ?? '').trim(),
      streamUrl: (json['streamUrl'] as String? ?? '').trim(),
      backupUrls: backups,
      radioBrowserUuid: (json['radioBrowserUuid'] as String? ?? '').trim(),
      codec: (json['codec'] as String? ?? 'AAC HLS').trim(),
      presetSlot: json['presetSlot'] is int ? json['presetSlot'] as int : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'shortName': shortName,
        'network': network,
        'state': state,
        'group': group,
        'genre': genre,
        'frequency': frequency,
        'band': band,
        'city': city,
        'region': region,
        'tagline': tagline,
        'streamUrl': streamUrl,
        'backupUrls': backupUrls,
        'radioBrowserUuid': radioBrowserUuid,
        'codec': codec,
        if (presetSlot != null) 'presetSlot': presetSlot,
      };
}

class StationCatalog {
  const StationCatalog({
    required this.schemaVersion,
    required this.updatedAt,
    required this.source,
    required this.stations,
  });

  final int schemaVersion;
  final String updatedAt;
  final String source;
  final List<RadioStation> stations;

  factory StationCatalog.fromJson(Map<String, dynamic> json) {
    final rawStations = json['stations'];
    final parsed = rawStations is List
        ? rawStations
            .whereType<Map<String, dynamic>>()
            .map(RadioStation.fromJson)
            .where((s) => s.id.isNotEmpty && s.streamUrl.isNotEmpty)
            .toList()
        : const <RadioStation>[];

    return StationCatalog(
      schemaVersion: json['schemaVersion'] is int ? json['schemaVersion'] as int : 1,
      updatedAt: (json['updatedAt'] as String? ?? '').trim(),
      source: (json['source'] as String? ?? 'RSS Tuner').trim(),
      stations: parsed,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schemaVersion': schemaVersion,
        'updatedAt': updatedAt,
        'source': source,
        'stations': stations.map((s) => s.toJson()).toList(),
      };
}
