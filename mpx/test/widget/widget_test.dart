import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mpx/app.dart';
import 'package:mpx/viewmodels/swipes_viewmodel.dart';
import 'package:mpx/widgets/flip_card.dart';
import 'package:mpx/widgets/swipe_card.dart';
import 'package:flutter/services.dart';

import '../fake_data.dart';

Widget createApp(FakeMovieRepository repo) =>
    MovieMatchApp(repository: repo, swipes: SwipesViewModel());

/// makes the tests run on a phone sized screen - for accurate testing
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// records every haptic request the app makes
List<String> _recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (MethodCall call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

void main() {
  group('Discover Screen Widget Tests', () {
    testWidgets('Testing if swipe deck and genre chips show up', (
      tester,
    ) async {
      usePhoneSize(tester);
      await tester.pumpWidget(createApp(FakeMovieRepository()));
      await tester.pumpAndSettle();

      expect(find.byType(SwipeCard), findsOneWidget);
      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('All genres'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('Testing tap to flip the card', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(createApp(FakeMovieRepository()));
      await tester.pumpAndSettle();

      expect(find.text('Overview'), findsNothing);

      await tester.tap(find.byType(FlipCard));
      await tester.pumpAndSettle();
      expect(find.text('Overview'), findsOneWidget);
      expect(
        find.text('A thief who steals secrets through dreams.'),
        findsOneWidget,
      );

      await tester.tap(find.byType(FlipCard));
      await tester.pumpAndSettle();
      expect(find.text('Overview'), findsNothing);
    });

    testWidgets('Testing error state and Try again button', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        createApp(FakeMovieRepository(failuresBeforeSuccess: 1)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);
      expect(find.textContaining("Can't reach"), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsNothing);
      expect(find.byType(SwipeCard), findsOneWidget);
    });

    testWidgets('Testing haptic feedback when liking a movie', (tester) async {
      usePhoneSize(tester);
      final haptics = _recordHaptics(tester);

      await tester.pumpWidget(createApp(FakeMovieRepository()));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(SwipeCard), const Offset(400, 0));
      await tester.pumpAndSettle();

      expect(haptics, ['HapticFeedbackType.mediumImpact']);
    });

    testWidgets('Testing haptic feedback when disliking a movie', (
      tester,
    ) async {
      usePhoneSize(tester);
      final haptics = _recordHaptics(tester);

      await tester.pumpWidget(createApp(FakeMovieRepository()));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Dislike'));
      await tester.pumpAndSettle();

      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });
  });
}
