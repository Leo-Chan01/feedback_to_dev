import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_type_selector.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FeedbackTypeSelector renders all feedback modes', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FeedbackTypeSelector(
                selectedType: 'text',
                onTypeSelected: (_) {},
              ),
            ),
          );
        },
      ),
    );

    expect(find.text('Voice'), findsOneWidget);
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Text'), findsOneWidget);
  });
}
