import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/screens/feedback_detail_screen.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders feedback metadata and description', (tester) async {
    final feedback = FeedbackEntity(
      id: 'feedback-1',
      projectId: 'project-1',
      projectName: 'Website Refresh',
      createdBy: 'user-1',
      createdByName: 'Client User',
      title: 'Checkout does not submit',
      description: 'The checkout button hangs after tapping submit.',
      type: 'text',
      priority: 'high',
      status: 'pending',
      createdAt: DateTime(2026, 4, 14, 10, 30),
      updatedAt: DateTime(2026, 4, 14, 10, 45),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FeedbackDetailScreen(feedback: feedback),
          );
        },
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Feedback Details'), findsOneWidget);
    expect(find.text('Checkout does not submit'), findsOneWidget);
    expect(
      find.text('The checkout button hangs after tapping submit.'),
      findsOneWidget,
    );
    expect(find.text('Client User'), findsOneWidget);
    expect(find.text('Website Refresh'), findsAtLeastNWidgets(1));
  });
}
