import 'package:advicer_plus/application/advicer_plus_app.dart';
import 'package:advicer_plus/injection.dart' as di;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  setUp(() async {
    await GetIt.instance.reset();
    di.init();
  });

  testWidgets('Advicer+ startet', (WidgetTester tester) async {
    await tester.pumpWidget(const AdvicerPlusApp());
    expect(find.text('Advicer+'), findsOneWidget);
    // IndexedStack baut die Bibliothek sofort — deren Bloc startet
    // einen asynchronen Load mit künstlicher Latenz (FakeAsync-Timer).
    await tester.pump(const Duration(milliseconds: 300));
  });
}
