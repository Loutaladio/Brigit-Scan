import 'package:flutter_test/flutter_test.dart';
import 'package:brigi_scan/main.dart';

void main() {
  testWidgets('Brigi Scan affiche le démarrage', (tester) async {
    await tester.pumpWidget(const BrigiScanApp());
    expect(find.text('Brigi+ Scan'), findsOneWidget);
  });
}
