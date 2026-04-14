import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/projects/domain/entities/project_entity.dart';
import 'package:feedback_to_vfd/features/projects/presentation/provider/projects_provider.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/assign_member_dialog.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/project_detail_hero_card.dart';
import 'package:feedback_to_vfd/features/projects/presentation/widgets/project_members_section.dart';
import 'package:feedback_to_vfd/features/users/presentation/provider/auth_provider.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:provider/provider.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({required this.project, super.key});
  final ProjectEntity project;

  static const String path = '/project-detail-screen';
  static const String name = 'ProjectDetailScreen';

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        context.read<ProjectsProvider>().loadProjectMembers(widget.project.id),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.read<AuthProvider>().currentUser?.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.name),
      ),
      body: Consumer<ProjectsProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.projectDetailOverviewTitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                10.vertSpacing,
                ProjectDetailHeroCard(project: widget.project),
                22.vertSpacing,
                ProjectMembersSection(
                  members: provider.currentProjectMembers,
                  isLoading: provider.isLoading,
                  canAssign: isAdmin,
                  onAssign: () {
                    unawaited(_showAssignMemberDialog(context));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAssignMemberDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AssignMemberDialog(projectId: widget.project.id),
    );
  }
}
