import 'dart:convert';
// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:scholarify/core/api.dart';
import 'package:scholarify/core/session.dart';
import 'package:scholarify/core/theme.dart';
import 'package:scholarify/screens/payment_screen.dart';
import 'package:scholarify/screens/submissions_screen.dart';
import 'package:scholarify/screens/profile_screen.dart';
import 'package:scholarify/screens/report_screen.dart';
import 'package:scholarify/models/opportunity.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });
  tearDown(() {
    Api.client.close();
    Api.client = http.Client();
    Api.token = null;
    session.user = null;
  });
  Widget wrap(Widget child) => MaterialApp(theme: scholarTheme(), home: child);
  const item = {
    'id': 1,
    'item_type': 'competition',
    'title': 'Kompetisi Inovasi',
    'publication_fee': 10000
  };
  testWidgets(
      'Payment screen requests invoice and shows exact amount and QRIS setup state',
      (tester) async {
    String? requested;
    Api.client = MockClient((r) async {
      requested = r.url.path;
      return http.Response(
          jsonEncode({
            'amount': 10000,
            'order_id': 'SCH-001',
            'status': 'pending',
            'qris_url': null,
            'merchant_name': 'Scholarify'
          }),
          200);
    });
    await tester.pumpWidget(wrap(const PaymentScreen(item: item)));
    await tester.pumpAndSettle();
    expect(requested, '/api/organizer/competitions/1/checkout');
    expect(find.text('Rp10.000'), findsOneWidget);
    expect(find.textContaining('QRIS belum tersedia'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sudah Membayar'), 200);
    expect(find.text('Sudah Membayar'), findsOneWidget);
    final button = tester.widget<FilledButton>(find
        .ancestor(
            of: find.text('Sudah Membayar'),
            matching: find.byWidgetPredicate((w) => w is FilledButton))
        .first);
    expect(button.onPressed, isNull);
  });
  testWidgets('Paid invoice has a safe return path and cannot charge again',
      (tester) async {
    Api.client = MockClient((r) async =>
        http.Response(jsonEncode({'amount': 10000, 'status': 'paid'}), 200));
    await tester.pumpWidget(wrap(const PaymentScreen(item: item)));
    await tester.pumpAndSettle();
    expect(find.text('Tagihan sudah lunas'), findsOneWidget);
    expect(find.text('Sudah Membayar'), findsNothing);
  });
  testWidgets('Rejected submission displays reason and preserved history',
      (tester) async {
    Api.client = MockClient((r) async => http.Response(
        jsonEncode({
          'data': [
            {
              ...item,
              'status': 'rejected',
              'payment_status': 'paid',
              'deadline': '2027-01-20',
              'review_note': 'Lengkapi ketentuan peserta.',
              'history': [
                {
                  'status': 'rejected',
                  'note': 'Riwayat penolakan pertama.',
                  'created_at': '2026-12-14T07:00:00Z'
                }
              ]
            }
          ]
        }),
        200));
    await tester.pumpWidget(wrap(const SubmissionsScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lengkapi ketentuan peserta.'), findsOneWidget);
    expect(find.text('Perbaiki & ajukan kembali'), findsOneWidget);
    await tester.tap(find.text('Riwayat pengajuan'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat penolakan pertama.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Organizer profile opens approved identity information',
      (tester) async {
    session.user = {'name': 'Nara Putri', 'email': 'nara@example.test'};
    Api.token = 'test';
    Api.client = MockClient((r) async => http.Response(
        jsonEncode({
          'user': {
            'name': 'Nara Putri',
            'email': 'nara@example.test',
            'organizer_profile': {
              'organization_name': 'Ruang Karya',
              'contact_phone': '080000000000',
              'description': 'Komunitas pelajar.',
              'status': 'approved',
              'review_note': 'Identitas telah ditinjau.'
            }
          }
        }),
        200));
    await tester.pumpWidget(wrap(const OrganizerIdentityScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Ruang Karya'), findsOneWidget);
    expect(find.text('Penyelenggara terverifikasi'), findsOneWidget);
    expect(find.text('080000000000'), findsOneWidget);
  });
  testWidgets('Short report cannot be sent', (tester) async {
    var requests = 0;
    Api.client = MockClient((r) async {
      requests++;
      return http.Response('{}', 201);
    });
    final opportunity = Opportunity.fromJson(
        {'id': 1, 'title': 'Lomba Karya', 'deadline': '2027-01-20'});
    await tester.pumpWidget(wrap(ReportScreen(item: opportunity)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Kirim Laporan'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Kirim Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Jelaskan sedikitnya 15 karakter'), findsOneWidget);
    expect(requests, 0);
  });
}
