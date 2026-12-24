import '../../../../core/failures.dart';
import '../repositories/ai_repository.dart';

const kCampusSystemPrompt =
    'Kamu asisten kampus ramah untuk mahasiswa. Jawab dalam Bahasa Indonesia '
    'secara ringkas, jelas, dan sopan (maksimal 3 kalimat). Jangan meminta '
    'atau menyebutkan data pribadi sensitif seperti NIK, nomor telepon, atau alamat.';

const kMaxPromptLength = 500;
const kDefaultDailyLimit = 20;

final _nikRegex = RegExp(r'\b\d{16}\b');
final _phoneRegex = RegExp(r'(?:\+62|62|0)8[1-9][0-9]{7,11}\b');
final _emailRegex = RegExp(
  r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',
);

/// Menyensor data pribadi sensitif sebelum dikirim ke AI API.
String sanitizeSensitiveData(String input) {
  return input
      .replaceAll(_nikRegex, '[NIK_DISENSOR]')
      .replaceAll(_phoneRegex, '[TELEPON_DISENSOR]')
      .replaceAll(_emailRegex, '[EMAIL_DISENSOR]');
}

/// Jawaban fallback lokal saat offline atau layanan AI sedang sibuk.
String buildOfflineFallback(String question) {
  final lower = question.toLowerCase();
  if (lower.contains('jadwal') || lower.contains('kuliah')) {
    return 'Mode offline: Jadwal kuliah terbaru dapat dilihat pada portal '
        'SIAKAD kampus atau pengumuman resmi di menu Campus Notify.';
  }
  if (lower.contains('krs') || lower.contains('daftar')) {
    return 'Mode offline: Pengisian KRS dilakukan melalui SIAKAD sesuai jadwal '
        'akademik jurusan dan memerlukan persetujuan dosen wali.';
  }
  if (lower.contains('beasiswa')) {
    return 'Mode offline: Informasi beasiswa kampus diumumkan secara berkala '
        'di kanal pengumuman resmi kemahasiswaan.';
  }
  return 'Layanan AI sedang tidak tersedia. Anda dapat mencoba lagi nanti '
      'atau membaca pengumuman kampus terbaru di halaman utama.';
}

class AskAssistantResult {
  const AskAssistantResult({
    this.answer,
    this.failure,
    this.sanitizedPrompt = '',
    this.fromCache = false,
    this.isFallback = false,
  });

  final String? answer;
  final Failure? failure;
  final String sanitizedPrompt;
  final bool fromCache;
  final bool isFallback;
}

class AskAssistant {
  AskAssistant(this._repository, {this.dailyLimit = kDefaultDailyLimit});

  final AiRepository _repository;
  final int dailyLimit;

  final Map<String, String> _cache = {};
  int _requestsToday = 0;

  int get remainingQuota => (dailyLimit - _requestsToday).clamp(0, dailyLimit);

  int get cacheSize => _cache.length;

  void resetQuota() => _requestsToday = 0;

  Future<AskAssistantResult> call(
    String rawQuestion, {
    bool forceOffline = false,
  }) async {
    final trimmed = rawQuestion.trim();
    if (trimmed.isEmpty) {
      return const AskAssistantResult(
        failure: LocalFailure('Pertanyaan tidak boleh kosong.'),
      );
    }
    if (trimmed.length > kMaxPromptLength) {
      return const AskAssistantResult(
        failure: LocalFailure(
          'Pertanyaan terlalu panjang (maksimal 500 karakter).',
        ),
      );
    }

    final sanitized = sanitizeSensitiveData(trimmed);
    final cacheKey = sanitized.toLowerCase();

    if (_cache.containsKey(cacheKey)) {
      return AskAssistantResult(
        answer: _cache[cacheKey],
        sanitizedPrompt: sanitized,
        fromCache: true,
      );
    }

    if (forceOffline) {
      return AskAssistantResult(
        answer: buildOfflineFallback(sanitized),
        sanitizedPrompt: sanitized,
        isFallback: true,
      );
    }

    if (_requestsToday >= dailyLimit) {
      return AskAssistantResult(
        answer: buildOfflineFallback(sanitized),
        failure: const LocalFailure(
          'Batas harian permintaan AI tercapai. Menampilkan jawaban offline.',
        ),
        sanitizedPrompt: sanitized,
        isFallback: true,
      );
    }

    final result = await _repository.ask(
      systemPrompt: kCampusSystemPrompt,
      userPrompt: sanitized,
    );

    if (result.failure != null || result.answer == null) {
      return AskAssistantResult(
        answer: buildOfflineFallback(sanitized),
        failure:
            result.failure ??
            const NetworkFailure('Layanan AI tidak merespons.'),
        sanitizedPrompt: sanitized,
        isFallback: true,
      );
    }

    _requestsToday++;
    _cache[cacheKey] = result.answer!;
    return AskAssistantResult(
      answer: result.answer,
      sanitizedPrompt: sanitized,
    );
  }
}
