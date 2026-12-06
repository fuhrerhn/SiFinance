import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tekber/features/manual_logging/data/supabase_manual_logging_repository.dart';
import 'package:tekber/features/manual_logging/domain/manual_transaction.dart';

void main() {
  test(
    'voice save uses the signed-in owner and preserves the ID on retry',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'https://test.supabase.co',
        'test-publishable-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response('', 201, request: request);
        }),
      );
      const owner = '20000000-0000-4000-8000-000000000001';
      const id = '20000000-0000-4000-8000-000000000025';
      final repository = SupabaseManualLoggingRepository(client, owner);
      final transaction = ManualTransaction(
        id: id,
        type: TransactionType.expense,
        date: DateTime(2026, 11, 29),
        amount: 10000,
        category: const LogCategory(
          id: 17,
          name: 'Makanan',
          type: TransactionType.expense,
        ),
        description: 'Beli nasi Padang',
        isPersonal: true,
      );

      await repository.save(transaction);
      await repository.save(transaction);

      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/transaksi');
        expect(request.url.queryParameters['on_conflict'], 'id');
        expect(
          request.headers['prefer'],
          contains('resolution=ignore-duplicates'),
        );
        expect(jsonDecode(request.body), {
          'id': id,
          'user_id': owner,
          'type': 'expense',
          'category_id': 17,
          'transaction_date': '2026-11-29',
          'amount': 10000,
          'description': 'Beli nasi Padang',
          'location': null,
          'payment_account': null,
          'transaksi_pribadi': true,
        });
      }
    },
  );
}
