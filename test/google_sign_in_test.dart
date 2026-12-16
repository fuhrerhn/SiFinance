import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tekber/features/auth/data/auth_repository.dart';
import 'package:tekber/features/auth/presentation/sign_in_page.dart';
import 'package:tekber/features/auth/presentation/sign_up_page.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.fails = false}) : super(_UnusedSupabaseClient());

  final bool fails;
  int googleCalls = 0;

  @override
  Future<void> signInWithGoogle() async {
    googleCalls++;
    if (fails) throw const AuthException('gagal');
  }
}

class _UnusedSupabaseClient extends Fake implements SupabaseClient {}

Future<void> _tapButton(WidgetTester tester, Widget page, String label) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tombol Masuk dengan Google memulai login Google', (tester) async {
    final repository = _FakeAuthRepository();

    await _tapButton(
      tester,
      SignInPage(repository: repository),
      'Masuk dengan Google',
    );

    expect(repository.googleCalls, 1);
  });

  testWidgets('tombol Daftar dengan Google memulai login Google', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();

    await _tapButton(
      tester,
      SignUpPage(repository: repository),
      'Daftar dengan Google',
    );

    expect(repository.googleCalls, 1);
  });

  testWidgets('kegagalan login Google menampilkan pesan', (tester) async {
    await _tapButton(
      tester,
      SignInPage(repository: _FakeAuthRepository(fails: true)),
      'Masuk dengan Google',
    );

    expect(find.text('Autentikasi gagal. Coba lagi.'), findsOneWidget);
  });
}
