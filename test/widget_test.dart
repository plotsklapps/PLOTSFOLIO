import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plotsfolio/main.dart';
import 'package:plotsfolio/state/os_state.dart';

void main() {
  setUp(() {
    sIsLocked.value = true;
    sActiveApp.value = ActiveOsApp.none;
  });

  testWidgets('Unlocks iPhone Air Lock Screen and opens Notes app', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MainEntry());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text("Jeremy's iPhone Air · Alkmaar, NL"), findsOneWidget);
    expect(find.text('Swipe up or tap to unlock'), findsOneWidget);

    // Tap to unlock into Home Screen.
    await tester.tap(find.text('Swipe up or tap to unlock'));
    await tester.pumpAndSettle();

    expect(find.text('plotsklapps.dev'), findsOneWidget);
    expect(find.text('github.com/plotsklapps'), findsOneWidget);
    expect(find.text('Alkmaar'), findsOneWidget);
    expect(find.text('GYMPLY'), findsOneWidget);
    expect(find.text('TRDLTOOL'), findsOneWidget);
    expect(find.text('TODAILY'), findsOneWidget);
    expect(find.text('PLOTSKLAPPS'), findsOneWidget);

    // Tap Notes icon in Dock to open Notes app.
    await tester.tap(find.bySemanticsLabel('Notes'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to my phone'), findsOneWidget);

    // Return home and verify Photos is non-tappable.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Photos'));
    await tester.pumpAndSettle();
    expect(sActiveApp.value, ActiveOsApp.none);

    // Tap AMS Clock widget to open the iOS Alarms & Timers app.
    await tester.tap(find.bySemanticsLabel('AMS Clock'));
    await tester.pumpAndSettle();
    expect(find.text('08:30'), findsOneWidget);
    expect(find.text('GYM time with GYMPLY, Mon, Wed, Fri'), findsOneWidget);
    expect(find.text('Meeting Timo for TRDLtool, Weekdays'), findsOneWidget);

    // Switch to Timers tab and verify the silent timer UI.
    await tester.tap(find.text('Timers'));
    await tester.pumpAndSettle();
    expect(find.text('Silent (Web)'), findsOneWidget);
  });

  testWidgets('Renders iPad mini 8 landscape shell on larger viewports', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MainEntry());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text("Jeremy's iPad mini · Alkmaar, NL"), findsOneWidget);
  });

  testWidgets('Swipe up unlock resets drag offset when re-locking', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MainEntry());
    await tester.pump(const Duration(milliseconds: 200));

    final double initialPillY =
        tester.getTopLeft(find.text("Jeremy's iPhone Air · Alkmaar, NL")).dy;

    // Swipe up from the middle to unlock.
    await tester.fling(
      find.text("Jeremy's iPhone Air · Alkmaar, NL"),
      const Offset(0, -180),
      800,
    );
    await tester.pumpAndSettle();
    expect(sIsLocked.value, isFalse);

    // Re-lock and verify Lock Screen returns to exact original Y position.
    sIsLocked.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final double relockedPillY =
        tester.getTopLeft(find.text("Jeremy's iPhone Air · Alkmaar, NL")).dy;
    expect(relockedPillY, closeTo(initialPillY, 0.5));
  });
}
