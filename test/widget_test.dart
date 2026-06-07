import 'package:buahku/main.dart';
import 'package:buahku/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('customer can add fruit to cart', (WidgetTester tester) async {
    await tester.pumpWidget(
      const BuahKuApp(
        loadRemote: false,
        initialUser: AppUser(
          id: 1,
          name: 'Ibu Sari',
          email: 'ibu.sari@buahku.test',
          phone: '0813-2000-3500',
          role: 'customer',
          token: 'test-token',
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.text('BuahKu'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Pak Joko Buah Pasar Indramayu'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pak Joko Buah Pasar Indramayu'));
    await tester.pumpAndSettle();

    expect(find.text('Mangga Gedong Gincu'), findsWidgets);

    await tester.tap(find.byTooltip('Tambah ke keranjang').first);
    await tester.pump();

    expect(find.text('Mangga Gedong Gincu masuk keranjang.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keranjang'));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang Ibu Sari'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Buat Pesanan'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Buat Pesanan'), findsOneWidget);
  });
}
