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
