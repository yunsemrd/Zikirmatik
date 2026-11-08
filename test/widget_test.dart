import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zikirmatik/app.dart'; // MyApp buradan import ediliyor

void main() {
  testWidgets('FloatingActionButton smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // '+' ikonlu bir buton olduğunu doğrula
    expect(find.byIcon(Icons.add), findsOneWidget);

    // Butona tıkla
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // En azından uygulamanın çökmediğini test etmiş oluyoruz
    // (Sayaç değeri SharedPreferences'tan geldiği için sayıyı test etmek ek kurulum ister)
  });
}