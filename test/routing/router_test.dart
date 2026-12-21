import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:latih_tryout/routing/router.dart';

import '../helpers/fixtures.dart';

void main() {
  final loggedIn = AuthState.authenticated(user);
  const loggedOut = AuthState.unauthenticated();
  const unknown = AuthState.unknown();

  String? go(AuthState s, String location) =>
      authRedirect(s, Uri.parse(location));

  test('rute publik terbuka untuk semua', () {
    expect(go(loggedOut, '/'), isNull);
    expect(go(unknown, '/'), isNull);
    expect(go(loggedOut, '/masuk'), isNull);
  });

  test('rute terlindungi meminta login dengan next', () {
    expect(go(loggedOut, '/persiapan'), '/masuk?next=%2Fpersiapan');
    expect(go(unknown, '/persiapan'), '/memuat?next=%2Fpersiapan');
  });

  test('setelah token diperiksa, /memuat diteruskan', () {
    expect(
      go(loggedOut, '/memuat?next=/persiapan'),
      '/masuk?next=%2Fpersiapan',
    );
    expect(go(loggedIn, '/memuat?next=/ujian/01J'), '/ujian/01J');
  });

  test('peserta yang sudah masuk tidak melihat Masuk/Daftar', () {
    expect(go(loggedIn, '/masuk'), '/persiapan');
    expect(go(loggedIn, '/daftar?next=/persiapan'), '/persiapan');
    expect(go(loggedIn, '/persiapan'), isNull);
  });

  test('next hanya path internal', () {
    expect(safeNext('//evil.test'), '/persiapan');
    expect(safeNext('https://evil.test'), '/persiapan');
    expect(safeNext('/ujian/1'), '/ujian/1');
  });
}
