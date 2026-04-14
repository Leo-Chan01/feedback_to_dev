import 'package:feedback_to_vfd/features/projects/domain/entities/project_entity.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/project_card.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/project_detail_hero_card.dart';
import 'package:feedback_to_vfd/features/users/domain/entities/user_entity.dart';
import 'package:feedback_to_vfd/features/users/presentation/widgets/profile_hero_card.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ProjectCard renders project summary', (tester) async {
    final project = ProjectEntity(
      id: 'project-1',
      name: 'DappCast',
      description: 'A polished client portal for feedback workflows.',
      createdAt: DateTime(2026, 4, 14),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProjectCard(project: project),
            ),
          );
        },
      ),
    );

    expect(find.text('DappCast'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(
      find.text('A polished client portal for feedback workflows.'),
      findsOneWidget,
    );
  });

  testWidgets('ProfileHeroCard renders user identity', (tester) async {
    const user = UserEntity(
      id: 'user-1',
      accessId: 'CL-12345678',
      name: 'King Raym',
      email: 'raym@example.com',
      role: 'admin',
      isActive: true,
      accessToken: 'token',
      refreshToken: 'refresh',
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProfileHeroCard(user: user),
            ),
          );
        },
      ),
    );

    expect(find.text('King Raym'), findsOneWidget);
    expect(find.text('raym@example.com'), findsOneWidget);
    expect(find.text('Administrator'), findsOneWidget);
  });

  testWidgets('ProjectDetailHeroCard renders overview content', (tester) async {
    final project = ProjectEntity(
      id: 'project-2',
      name: 'Xeno Network',
      description: 'A network operations dashboard with client reporting.',
      createdAt: DateTime(2026, 1, 18),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProjectDetailHeroCard(project: project),
            ),
          );
        },
      ),
    );

    expect(find.text('Xeno Network'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Created'), findsOneWidget);
    expect(
      find.text('A network operations dashboard with client reporting.'),
      findsOneWidget,
    );
  });
}
