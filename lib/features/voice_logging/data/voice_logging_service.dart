import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../manual_logging/data/manual_logging_repository.dart';
import '../../manual_logging/domain/manual_transaction.dart';

class VoiceDraft {
  const VoiceDraft(this.transcript, this.transaction);

  final String transcript;
  final ManualTransaction? transaction;
}

class VoiceLoggingService {
  const VoiceLoggingService({
    required this.client,
    required this.userId,
    required this.repository,
    required this.endpoint,
  });

  final SupabaseClient client;
  final String userId;
  final ManualLoggingRepository repository;
  final Uri endpoint;

  Session _session() {
    final session = client.auth.currentSession;
    if (session == null || session.user.id != userId) {
      throw const VoiceLoggingException(
        'Masuk lagi untuk menggunakan Voice Logging.',
      );
    }
    return session;
  }

  Future<VoiceDraft> analyze(Uint8List audio) async {
    _session();
    if (audio.isEmpty || audio.length > 4 * 1024 * 1024) {
      throw const VoiceLoggingException(
        'Rekam audio yang lebih singkat, maksimal 4 MB.',
      );
    }
    final categories = await repository.loadCategories();
    if (categories.isEmpty) {
      throw const VoiceLoggingException('Kategori transaksi belum tersedia.');
    }

    final format = DateFormat('yyyy-MM-dd');
    final today = format.format(DateTime.now());
    final session = _session();
    final response = await http
        .post(
          endpoint,
          headers: {
            'Authorization': 'Bearer ${session.accessToken}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'audio': base64Encode(audio),
            'today': today,
            'categories': [
              for (final category in categories)
                {
                  'id': category.id,
                  'name': category.name,
                  'type': category.type.value,
                },
            ],
          }),
        )
        .timeout(const Duration(seconds: 45));
    _session();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final Object? error =
          response.headers['content-type']?.contains('application/json') == true
          ? jsonDecode(utf8.decode(response.bodyBytes))
          : null;
      throw VoiceLoggingException(
        error is Map && error['error'] is String
            ? error['error'] as String
            : 'Rekaman tidak dapat diproses. Coba lagi.',
      );
    }
    final body =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final transcript = body['transcript'] as String;
    final result = body['transaction'];
    if (result is! Map<String, dynamic>) return VoiceDraft(transcript, null);

    final dateText = result['date'];
    final date = dateText is String ? DateTime.tryParse(dateText) : null;
    final amount = result['amount'];
    final matches = categories.where(
      (category) =>
          category.id == result['categoryId'] &&
          category.type.value == result['type'],
    );
    if (date == null ||
        format.format(date) != dateText ||
        (dateText as String).compareTo(today) > 0 ||
        amount is! int ||
        amount <= 0 ||
        amount > 999999999999 ||
        matches.isEmpty) {
      return VoiceDraft(transcript, null);
    }

    final category = matches.first;
    return VoiceDraft(
      transcript,
      ManualTransaction(
        id: const Uuid().v4(),
        type: category.type,
        date: date,
        amount: amount,
        category: category,
        description: result['description'] as String?,
        isPersonal: true,
      ),
    );
  }

  Future<void> save(ManualTransaction transaction) async {
    _session();
    try {
      await repository.save(transaction);
    } catch (_) {
      throw const VoiceLoggingException('Transaksi gagal disimpan. Coba lagi.');
    }
  }
}

class VoiceLoggingException implements Exception {
  const VoiceLoggingException(this.message);

  final String message;
}
