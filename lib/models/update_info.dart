class UpdateInfo {
  final int dbVersion;
  final List<DataPackInfo> packs;
  final DateTime lastUpdated;

  UpdateInfo({
    required this.dbVersion,
    required this.packs,
    required this.lastUpdated,
  });

  factory UpdateInfo.fromJson(Map<String, dynamic> json) {
    return UpdateInfo(
      dbVersion: json['db_version'] ?? 1,
      packs: (json['packs'] as List?)
          ?.map((pack) => DataPackInfo.fromJson(pack))
          .toList() ?? [],
      lastUpdated: DateTime.parse(json['last_updated'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'db_version': dbVersion,
      'packs': packs.map((pack) => pack.toJson()).toList(),
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  /// Check if there are any new packs available
  bool get hasNewPacks => packs.isNotEmpty;

  /// Get packs that need to be updated
  List<DataPackInfo> getPacksToUpdate(List<String> currentPackIds) {
    return packs.where((pack) => !currentPackIds.contains(pack.id)).toList();
  }
}

class DataPackInfo {
  final String id;
  final int version;
  final String url;
  final String name;
  final String description;
  final int itemCount;
  final int sizeBytes;

  DataPackInfo({
    required this.id,
    required this.version,
    required this.url,
    required this.name,
    this.description = '',
    this.itemCount = 0,
    this.sizeBytes = 0,
  });

  factory DataPackInfo.fromJson(Map<String, dynamic> json) {
    return DataPackInfo(
      id: json['id'] ?? '',
      version: json['version'] ?? 1,
      url: json['url'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      itemCount: json['item_count'] ?? 0,
      sizeBytes: json['size_bytes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'version': version,
      'url': url,
      'name': name,
      'description': description,
      'item_count': itemCount,
      'size_bytes': sizeBytes,
    };
  }

  /// Get human-readable size
  String get sizeDisplay {
    if (sizeBytes < 1024) return '${sizeBytes}B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)}KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  /// Check if this pack is newer than the current version
  bool isNewerThan(int currentVersion) {
    return version > currentVersion;
  }
}
