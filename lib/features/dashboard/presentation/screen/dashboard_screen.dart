import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/screen/feedback_form_screen.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/feedback_summary_list.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/project_filter.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/stats_grid.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/welcome_header.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/screens/feedback_detail_screen.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_provider.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/features/users/presentation/provider/auth_provider.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static const String path = '/dashboard';
  static const String name = 'Dashboard';

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedProject = 'All Projects';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(context.read<ProjectsProvider>().loadProjects());
      unawaited(context.read<FeedbackProvider>().loadFeedback());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthProvider, ProjectsProvider, FeedbackProvider>(
      builder:
          (
            context,
            authProvider,
            projectsProvider,
            feedbackProvider,
            child,
          ) {
            final user = authProvider.currentUser;
            final isAdmin = user?.role == 'admin';
            final projectNames = <String>[
              ...projectsProvider.projects.map((project) => project.name),
            ];
            final feedbackItems = feedbackProvider.feedbackItems
                .map(_toFeedbackItem)
                .toList();

            return Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WelcomeHeader(userName: user?.name ?? 'User'),
                      if (isAdmin)
                        StatsGrid(
                          totalFeedback: feedbackProvider.totalFeedback,
                          pending: feedbackProvider.pendingCount,
                          inProgress: feedbackProvider.inProgressCount,
                          resolved: feedbackProvider.resolvedCount,
                        ),

                      if (!isAdmin) ...[
                        20.vertSpacing,
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              color: AppColors.yfdGrey06,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: AppColors.yfdGrey04),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Report an issue',
                                  style: 18.w600.copyWith(
                                    color: AppColors.yfdWhite,
                                  ),
                                ),
                                8.vertSpacing,
                                Text(
                                  'Send a clear description of the problem '
                                  'you found and track its status here.',
                                  style: 12.w400.copyWith(
                                    color: AppColors.yfdDarkGrey03,
                                  ),
                                ),
                                16.vertSpacing,
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => context.goNamed(
                                      FeedbackFormScreen.name,
                                    ),
                                    child: const Text('Open Feedback Form'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      24.vertSpacing,
                      ProjectFilter(
                        projects: isAdmin
                            ? projectNames
                            : projectsProvider.projects
                                  .map((project) => project.name)
                                  .toList(),
                        selectedProject: selectedProject,
                        onProjectSelected: (project) {
                          setState(() {
                            selectedProject = project;
                          });

                          String? matchingProjectId;
                          for (final item in projectsProvider.projects) {
                            if (item.name == project) {
                              matchingProjectId = item.id;
                              break;
                            }
                          }

                          feedbackProvider.setSelectedProject(
                            project == 'All Projects'
                                ? 'all'
                                : matchingProjectId,
                          );
                        },
                      ),

                      24.vertSpacing,
                      if (feedbackProvider.isLoading && feedbackItems.isEmpty)
                        const Center(
                          child: CircularProgressIndicator.adaptive(),
                        )
                      else if (feedbackItems.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Text(
                            'No feedback has been submitted yet.',
                            style: 14.w400.copyWith(
                              color: AppColors.yfdDarkGrey03,
                            ),
                          ),
                        )
                      else
                        FeedbackSummaryList(
                          feedbacks: feedbackItems,
                          canUpdateStatus: isAdmin,
                          onFeedbackTap: (feedback) {
                            context.pushNamed(
                              FeedbackDetailScreen.name,
                              extra: feedback,
                            );
                          },
                          onStatusChanged: isAdmin
                              ? (feedback, status) =>
                                    feedbackProvider.updateStatus(
                                      feedback.id,
                                      status,
                                    )
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
    );
  }

  FeedbackItem _toFeedbackItem(FeedbackEntity feedback) {
    final statusMeta = _statusMeta(feedback.status);
    return FeedbackItem(
      feedback: feedback,
      id: feedback.id,
      title: feedback.title,
      projectName: feedback.projectName,
      createdAt: feedback.createdAt,
      rawStatus: feedback.status,
      statusLabel: statusMeta.label,
      statusColor: statusMeta.color,
      icon: statusMeta.icon,
      mediaUrl: feedback.mediaUrl,
      mediaMimeType: feedback.mediaMimeType,
      mediaFileName: feedback.mediaFileName,
    );
  }

  ({String label, Color color, IconData icon}) _statusMeta(String status) {
    switch (status) {
      case 'in_progress':
        return (
          label: 'In Progress',
          color: AppColors.yfdButtonBlue,
          icon: Icons.sync,
        );
      case 'resolved':
        return (
          label: 'Resolved',
          color: AppColors.yfdGreenPure,
          icon: Icons.check_circle_outline,
        );
      default:
        return (
          label: 'Pending',
          color: AppColors.yfdRedPure,
          icon: Icons.error_outline,
        );
    }
  }
}
