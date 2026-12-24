const int maxTaskTitleLength = 100;

bool isValidTaskTitle(String value) {
  final trimmed = value.trim();
  return trimmed.isNotEmpty && trimmed.length <= maxTaskTitleLength;
}

String? validateTaskTitle(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return 'Judul tugas tidak boleh kosong.';
  }
  if (trimmed.length > maxTaskTitleLength) {
    return 'Judul tugas maksimal $maxTaskTitleLength karakter.';
  }
  return null;
}

class AppVersion {
  const AppVersion({
    required this.major,
    required this.minor,
    required this.patch,
    required this.buildNumber,
  });

  final int major;
  final int minor;
  final int patch;
  final int buildNumber;

  factory AppVersion.parse(String raw) {
    final pattern = RegExp(r'^(\d+)\.(\d+)\.(\d+)\+(\d+)$');
    final match = pattern.firstMatch(raw.trim());
    if (match == null) {
      throw FormatException('Format versi tidak valid: $raw');
    }
    return AppVersion(
      major: int.parse(match.group(1)!),
      minor: int.parse(match.group(2)!),
      patch: int.parse(match.group(3)!),
      buildNumber: int.parse(match.group(4)!),
    );
  }

  AppVersion nextPatch() => AppVersion(
        major: major,
        minor: minor,
        patch: patch + 1,
        buildNumber: buildNumber + 1,
      );

  AppVersion nextMinor() => AppVersion(
        major: major,
        minor: minor + 1,
        patch: 0,
        buildNumber: buildNumber + 1,
      );

  AppVersion nextMajor() => AppVersion(
        major: major + 1,
        minor: 0,
        patch: 0,
        buildNumber: buildNumber + 1,
      );

  String get gitTag => 'v$major.$minor.$patch';

  @override
  String toString() => '$major.$minor.$patch+$buildNumber';
}
