import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kreatecalc/core/widgets/k_tool_card.dart';
import 'package:kreatecalc/core/widgets/specialized_tool_header.dart';
import 'package:kreatecalc/features/tools/data/tools_registry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kreatecalc/core/widgets/premium_numeric_field.dart';
import 'package:kreatecalc/core/services/feedback_service.dart';
import 'package:kreatecalc/app/theme/k_theme.dart';

void main() {
  testWidgets(
    'Shared discovery and headers fit a narrow viewport at 200 percent',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final theme in [KTheme.lightTheme, KTheme.darkTheme]) {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: theme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(2),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SpecializedToolHeader(
                        title: 'Compound interest',
                        description: 'Explore how your savings grow over time.',
                        icon: Icons.savings_outlined,
                      ),
                      KToolCard(
                        tool: ToolsRegistry.allTools.first,
                        onTap: () {},
                      ),
                      const PremiumNumericField(label: 'Starting amount'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Compound interest'), findsOneWidget);
        final favorite = tester.getSize(find.byTooltip('Pin to favorites'));
        expect(favorite.width, greaterThanOrEqualTo(48));
        expect(favorite.height, greaterThanOrEqualTo(48));
      }
    },
  );
  testWidgets('Uncontrolled input updates clear affordance and clears value', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: KTheme.lightTheme,
        home: Scaffold(
          body: PremiumNumericField(
            label: 'Amount',
            onChanged: (value) => result = value,
          ),
        ),
      ),
    );
    expect(find.byTooltip('Clear Amount'), findsNothing);
    await tester.enterText(find.byType(TextField), '42');
    await tester.pump();
    expect(find.byTooltip('Clear Amount'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear Amount'));
    await tester.pump();
    expect(result, '');
    expect(find.byTooltip('Clear Amount'), findsNothing);
  });
  testWidgets(
    'Haptic preferences map to the requested strength and Off stays silent',
    (tester) async {
      final calls = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate')
            calls.add(call.arguments);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      FeedbackService.buttonPress(FeedbackIntensity.off);
      FeedbackService.buttonPress(FeedbackIntensity.strong);
      FeedbackService.error(FeedbackIntensity.light);
      await tester.pump();
      expect(calls, [
        'HapticFeedbackType.heavyImpact',
        'HapticFeedbackType.lightImpact',
      ]);
    },
  );
}
