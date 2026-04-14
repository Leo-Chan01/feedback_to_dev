import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_summary_list.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('calls onFeedbackTap with the selected feedback entity', (
    tester,
  ) async {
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
    FeedbackEntity? tappedFeedback;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FeedbackSummaryList(
                feedbacks: [
                  FeedbackItem(
                    feedback: feedback,
                    id: feedback.id,
                    title: feedback.title,
                    projectName: feedback.projectName,
                    createdAt: feedback.createdAt,
                    rawStatus: feedback.status,
                    statusLabel: 'Pending',
                    statusColor: Colors.orange,
                    icon: Icons.error_outline,
                  ),
                ],
                onFeedbackTap: (value) {
                  tappedFeedback = value;
                },
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('Checkout does not submit'));
    await tester.pumpAndSettle();

    expect(tappedFeedback, feedback);
    expect(find.text('Tap to view full details'), findsOneWidget);
  });
}
