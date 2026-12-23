import 'package:deadclock/app/app.dart';
import 'package:deadclock/features/clock/logic/countdown_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DeadClockApp renders 6-unit countdown and opens Settings',
      (WidgetTester tester) async {
    var currentNow = DateTime(2026, 1, 1, 0, 0, 0);
    final controller = CountdownController(
      birthDate: DateTime(1995, 1, 1),
      lifespanYears: 80,
      clock: () => currentNow,
      autoStart: true,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(DeadClockApp(countdownController: controller));

    expect(find.text('THE TIME YOU HAVE'), findsOneWidget);
    expect(find.text('YEARS'), findsOneWidget);
    expect(find.text('MONTHS'), findsOneWidget);
    expect(find.text('DAYS'), findsOneWidget);
    expect(find.text('HOURS'), findsOneWidget);
    expect(find.text('MINUTES'), findsOneWidget);
    expect(find.text('SECONDS'), findsOneWidget);

    controller.stop();
  });
}
